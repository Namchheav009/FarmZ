import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../data/repositories/marketplace_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/payment_dashboard_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../shared/widgets/farmz_brand.dart';
import '../../shared/widgets/personal_details_fields.dart';
import 'profile_widgets.dart';

class LiveProfilePage extends StatefulWidget {
  const LiveProfilePage({
    super.key,
    required this.profiles,
    required this.orders,
    required this.issues,
    required this.active,
    this.marketplace,
    this.onListings,
    this.onSales,
    required this.farmer,
    required this.onOrders,
    required this.onLogout,
  });
  final ProfileRepository profiles;
  final OrderRepository orders;
  final IssueRepository issues;
  final bool active;
  final MarketplaceRepository? marketplace;
  final VoidCallback? onListings;
  final VoidCallback? onSales;
  final bool farmer;
  final VoidCallback onOrders;
  final VoidCallback onLogout;
  @override
  State<LiveProfilePage> createState() => _LiveProfilePageState();
}

class _LiveProfilePageState extends State<LiveProfilePage> {
  static const _activeStatuses = {
    'REQUESTED',
    'ACCEPTED',
    'DELIVERED',
    'AWAITING_PAYMENT',
  };

  bool busy = false;
  bool profileUnavailable = false;
  Map<String, dynamic> user = {};
  Map<String, dynamic> roleProfile = {};
  List<Map>? orderRows;
  int? activeListings;

  @override
  void initState() {
    super.initState();
    if (widget.active) load();
  }

  @override
  void didUpdateWidget(covariant LiveProfilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) load();
  }

  Future<T?> _read<T>(Future<T> Function() request) async {
    try {
      return await request();
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> _readRoleProfile(String id) async {
    try {
      final response = widget.farmer
          ? await widget.profiles.farmerProfile(id)
          : await widget.profiles.buyerProfile(id);
      return Map<String, dynamic>.from(response.data as Map);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return {};
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> load() async {
    if (busy) return;
    setState(() => busy = true);
    final (account, nextOrders, nextListings) = await (
      _read(
        () async =>
            Map<String, dynamic>.from((await widget.profiles.me()).data as Map),
      ),
      _read(
        () async => ((await widget.orders.list()).data as List)
            .whereType<Map>()
            .toList(),
      ),
      _read(() async {
        final marketplace = widget.marketplace;
        if (marketplace == null) return null;
        final listings = (await marketplace.mine()).data as List;
        return listings
            .whereType<Map>()
            .where((item) => item['status'] == 'ACTIVE')
            .length;
      }),
    ).wait;
    final id = account?['id'];
    final nextProfile = id is String ? await _readRoleProfile(id) : null;
    if (!mounted) return;
    setState(() {
      busy = false;
      profileUnavailable = account == null || nextProfile == null;
      if (account != null) user = account;
      if (nextProfile != null) roleProfile = nextProfile;
      orderRows = nextOrders;
      activeListings = nextListings;
    });
  }

  String? _text(Map<String, dynamic> source, String key) {
    final value = source[key];
    return value is String && value.trim().isNotEmpty ? value.trim() : null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(
          primary: const Color(0xff237a45),
          onSurface: const Color(0xff1f2937),
          onSurfaceVariant: const Color(0xff6b7280),
          error: const Color(0xffdc2626),
        ),
        cardTheme: theme.cardTheme.copyWith(
          elevation: 1,
          shadowColor: const Color(0x1a154734),
        ),
      ),
      child: ColoredBox(
        color: const Color(0xfff8faf7),
        child: Builder(builder: _buildProfile),
      ),
    );
  }

  Widget _buildProfile(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final name = _text(user, 'fullName');
    final farmName = _text(roleProfile, 'farmName');
    final location = _text(roleProfile, 'location');
    final description = _text(roleProfile, 'description');
    final completedCount = orderRows
        ?.where((order) => order['status'] == 'COMPLETED')
        .length;

    if (user.isEmpty && busy) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (user.isEmpty)
            Card(
              child: ListTile(
                leading: const Icon(Icons.cloud_off_outlined),
                title: Text(context.tr('Could not load profile.')),
                trailing: TextButton(
                  onPressed: load,
                  child: Text(context.tr('Retry')),
                ),
              ),
            )
          else ...[
            ProfileIdentity(
              name: name,
              role: context.tr(widget.farmer ? 'Farmer' : 'Buyer'),
              location: widget.farmer ? location : null,
              onEdit: _editPersonalDetails,
            ),
            if (busy) const LinearProgressIndicator(),
            if (!busy &&
                (profileUnavailable ||
                    orderRows == null ||
                    (widget.farmer && activeListings == null)))
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  context.tr('Some profile information could not be loaded.'),
                ),
                trailing: TextButton(
                  onPressed: load,
                  child: Text(context.tr('Retry')),
                ),
              ),
            ProfileSection(
              title: context.tr(
                widget.farmer ? 'Farm activity' : 'Purchase activity',
              ),
              child: ProfileStatistics(
                items: [
                  if (widget.onListings case final listings?)
                    (
                      label: context.tr('Active listings'),
                      value: activeListings,
                      onTap: listings,
                    ),
                  (
                    label: context.tr('Total orders'),
                    value: orderRows?.length,
                    onTap: widget.onOrders,
                  ),
                  if (!widget.farmer)
                    (
                      label: context.tr('Active orders'),
                      value: orderRows
                          ?.where(
                            (order) =>
                                _activeStatuses.contains(order['status']),
                          )
                          .length,
                      onTap: widget.onOrders,
                    ),
                  (
                    label: context.tr(
                      widget.farmer
                          ? 'Completed orders'
                          : 'Completed purchases',
                    ),
                    value: completedCount,
                    onTap: widget.farmer
                        ? widget.onOrders
                        : _showPurchaseHistory,
                  ),
                ],
              ),
            ),
            if (widget.farmer)
              ProfileSection(
                title: context.tr('Farm details'),
                child: Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (farmName != null || location != null)
                        ListTile(
                          leading: Icon(
                            Icons.storefront_outlined,
                            color: colors.primary,
                          ),
                          title: Text(farmName ?? context.tr('Farm details')),
                          subtitle: location == null ? null : Text(location),
                        ),
                      if (description != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Text(description),
                        ),
                      ProfileActionTile(
                        icon: Icons.edit_outlined,
                        title: context.tr(
                          farmName == null
                              ? 'Add farm information'
                              : 'Edit farm information',
                        ),
                        onTap: _edit,
                      ),
                      if (widget.onSales case final sales?) ...[
                        const Divider(height: 1),
                        ProfileActionTile(
                          icon: Icons.show_chart_rounded,
                          title: context.tr('Sales summary'),
                          onTap: sales,
                        ),
                      ],
                    ],
                  ),
                ),
              )
            else
              ProfileSection(
                title: context.tr('Purchases'),
                child: Card(
                  child: ProfileActionTile(
                    icon: Icons.receipt_long_outlined,
                    title: context.tr('Purchase history'),
                    onTap: _showPurchaseHistory,
                  ),
                ),
              ),
            ProfileSection(
              title: context.tr('Account settings'),
              child: Card(
                child: Column(
                  children: [
                    ProfileActionTile(
                      icon: Icons.badge_outlined,
                      title: context.tr('Personal information'),
                      subtitle: _text(user, 'email'),
                      onTap: _editPersonalDetails,
                    ),
                    if (!widget.farmer) ...[
                      const Divider(height: 1, indent: 56),
                      ProfileActionTile(
                        icon: Icons.shopping_bag_outlined,
                        title: context.tr('Buyer details'),
                        onTap: _edit,
                      ),
                    ],
                    const Divider(height: 1, indent: 56),
                    ProfileActionTile(
                      icon: Icons.lock_outline,
                      title: context.tr('Change password'),
                      onTap: _changePassword,
                    ),
                    const Divider(height: 1, indent: 56),
                    const FarmLanguageTile(),
                  ],
                ),
              ),
            ),
            ProfileSection(
              title: context.tr('Support and information'),
              child: Card(
                child: Column(
                  children: [
                    ProfileActionTile(
                      icon: Icons.flag_outlined,
                      title: context.tr('Report issue'),
                      onTap: _reportIssue,
                    ),
                    const Divider(height: 1, indent: 56),
                    const FarmZAboutTile(),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _confirmLogout,
            icon: const Icon(Icons.logout_rounded, size: 20),
            label: Text(context.tr('Log out')),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(48, 48),
              backgroundColor: Colors.white,
              foregroundColor: colors.error,
              side: BorderSide(color: colors.error.withValues(alpha: .3)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.tr('Log out?')),
        content: Text(dialogContext.tr('You can sign in again at any time.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.tr('Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.tr('Log out')),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) widget.onLogout();
  }

  void _showPurchaseHistory() {
    final completed = orderRows
        ?.where((order) => order['status'] == 'COMPLETED')
        .toList();
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Text(
              sheetContext.tr('Purchase history'),
              style: Theme.of(sheetContext).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (completed == null)
              Text(sheetContext.tr('Could not load orders.'))
            else if (completed.isEmpty)
              Text(sheetContext.tr('No completed purchases yet.'))
            else
              for (final order in completed)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: Text(
                    sheetContext.tr('Order {id}', {'id': order['id'] ?? '—'}),
                  ),
                  subtitle: order['finalTotal'] == null
                      ? null
                      : Text(
                          "${order['finalTotal']} ${order['currency'] ?? ''}"
                              .trim(),
                        ),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _changePassword() async {
    final form = GlobalKey<FormState>();
    var current = '';
    var next = '';
    final passwords = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(dialogContext.tr('Change password')),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                obscureText: true,
                decoration: InputDecoration(
                  labelText: dialogContext.tr('Current password'),
                ),
                onChanged: (value) => current = value,
                validator: (value) => value == null || value.isEmpty
                    ? dialogContext.tr('Enter your current password.')
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                obscureText: true,
                decoration: InputDecoration(
                  labelText: dialogContext.tr('New password'),
                ),
                onChanged: (value) => next = value,
                validator: (value) =>
                    value == null || value.length < 8 || value.length > 72
                    ? dialogContext.tr(
                        'Use 8 to 72 characters for your password.',
                      )
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                obscureText: true,
                decoration: InputDecoration(
                  labelText: dialogContext.tr('Confirm password'),
                ),
                validator: (value) => value != next
                    ? dialogContext.tr('Passwords do not match.')
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(dialogContext.tr('Cancel')),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(dialogContext, (current, next));
              }
            },
            child: Text(dialogContext.tr('Save')),
          ),
        ],
      ),
    );
    if (!mounted || passwords == null) return;
    try {
      await widget.profiles.changePassword(passwords.$1, passwords.$2);
      if (mounted) _feedback('Password changed.');
    } on DioException catch (error) {
      if (mounted) {
        final data = error.response?.data;
        _feedback(
          data is Map && data['message'] == 'Current password is incorrect'
              ? 'Current password is incorrect'
              : 'Could not change password.',
        );
      }
    } catch (_) {
      if (mounted) _feedback('Could not change password.');
    }
  }

  Future<void> _reportIssue() async {
    final form = GlobalKey<FormState>();
    var description = '';
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(dialogContext.tr('Report issue')),
        content: Form(
          key: form,
          child: TextFormField(
            minLines: 3,
            maxLines: 5,
            maxLength: 1000,
            decoration: InputDecoration(
              labelText: dialogContext.tr('Describe the issue'),
            ),
            onChanged: (value) => description = value.trim(),
            validator: (_) => description.isEmpty
                ? dialogContext.tr('Describe the issue')
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(dialogContext.tr('Cancel')),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(dialogContext, description);
              }
            },
            child: Text(dialogContext.tr('Submit')),
          ),
        ],
      ),
    );
    if (!mounted || reason == null) return;
    try {
      await widget.issues.create(reason);
      if (mounted) _feedback('Issue reported.');
    } catch (_) {
      if (mounted) _feedback('Could not report the issue.');
    }
  }

  void _feedback(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr(message))));

  Future<void> _editPersonalDetails() async {
    var details = (
      fullName: user['fullName'] as String? ?? '',
      dateOfBirth: user['dateOfBirth'] as String?,
      sex: user['sex'] as String?,
    );
    var showNameError = false;
    final updated = await showDialog<PersonalDetails>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, update) => AlertDialog(
          scrollable: true,
          title: Text(dialogContext.tr('Personal details')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FullNameField(
                value: details.fullName,
                onChanged: (name) => update(() {
                  details = (
                    fullName: name,
                    dateOfBirth: details.dateOfBirth,
                    sex: details.sex,
                  );
                  showNameError = false;
                }),
              ),
              OptionalPersonalDetailsFields(
                details: details,
                onChanged: (value) => update(() {
                  details = value;
                  showNameError = false;
                }),
              ),
              if (showNameError)
                Text(
                  dialogContext.tr('Enter your full name.'),
                  style: TextStyle(
                    color: Theme.of(dialogContext).colorScheme.error,
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(dialogContext.tr('Cancel')),
            ),
            FilledButton(
              onPressed: () {
                if (details.fullName.trim().isEmpty) {
                  update(() => showNameError = true);
                  return;
                }
                Navigator.pop(dialogContext, details);
              },
              child: Text(dialogContext.tr('Save')),
            ),
          ],
        ),
      ),
    );
    if (updated == null || !mounted) return;
    try {
      await widget.profiles.savePersonalDetails(
        fullName: updated.fullName.trim(),
        dateOfBirth: updated.dateOfBirth,
        sex: updated.sex,
      );
      if (mounted) await load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Profile update failed.'))),
        );
      }
    }
  }

  Future<void> _edit() async {
    var name = '${roleProfile[widget.farmer ? 'farmName' : 'buyerName'] ?? ''}';
    var details =
        '${roleProfile[widget.farmer ? 'location' : 'buyerType'] ?? ''}';
    final form = GlobalKey<FormState>();
    final changes = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(
          context.tr(widget.farmer ? 'Edit farm information' : 'Buyer details'),
        ),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: name,
                onChanged: (value) => name = value,
                decoration: InputDecoration(
                  labelText: widget.farmer
                      ? context.tr('Farm name')
                      : context.tr('Buyer name'),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? dialogContext.tr('Enter a name')
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: details,
                onChanged: (value) => details = value,
                decoration: InputDecoration(
                  labelText: widget.farmer
                      ? context.tr('Location')
                      : context.tr('Buyer type'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.tr('Cancel')),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(dialogContext, (name.trim(), details.trim()));
              }
            },
            child: Text(context.tr('Save')),
          ),
        ],
      ),
    );
    if (changes == null || !mounted) return;
    try {
      if (widget.farmer) {
        await widget.profiles.saveFarmerProfile(changes.$1, changes.$2);
      } else {
        await widget.profiles.saveBuyerProfile(changes.$1, changes.$2);
      }
      if (mounted) await load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Profile update failed.'))),
        );
      }
    }
  }
}
