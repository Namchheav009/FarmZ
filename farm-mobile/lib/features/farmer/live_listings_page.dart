import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../data/repositories/marketplace_repository.dart';
import '../../shared/widgets/farmz_brand.dart';

enum _ListingAction { edit, close }

class LiveListingsPage extends StatefulWidget {
  const LiveListingsPage({super.key, required this.marketplace});
  final MarketplaceRepository marketplace;
  @override
  State<LiveListingsPage> createState() => _LiveListingsPageState();
}

class _LiveListingsPageState extends State<LiveListingsPage> {
  bool busy = true;
  String? error;
  List<Map<String, dynamic>> listings = [];
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final d = (await widget.marketplace.mine()).data;
      final a = d is List
          ? d
          : d is Map
          ? (d['content'] ?? d['items'] ?? [])
          : [];
      if (a is! List) throw const FormatException();
      if (mounted) {
        setState(
          () => listings = a
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList(),
        );
      }
    } catch (_) {
      if (mounted) setState(() => error = 'Could not load your listings.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: load,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            sliver: SliverToBoxAdapter(
              child: FarmZCover(
                photo: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.inventory_2_outlined, color: Colors.white),
                    const SizedBox(height: 12),
                    Text(
                      context.tr('My listings'),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(context.tr('Manage the produce you sell on FarmZ.')),
                  ],
                ),
              ),
            ),
          ),
          if (busy)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (error case final message?)
            SliverToBoxAdapter(
              child: _ListingsNotice(
                icon: Icons.cloud_off_outlined,
                title: context.tr(message),
                action: OutlinedButton(
                  onPressed: load,
                  child: Text(context.tr('Retry')),
                ),
              ),
            )
          else if (listings.isEmpty)
            SliverToBoxAdapter(
              child: _ListingsNotice(
                icon: Icons.eco_outlined,
                title: context.tr('No listings yet'),
                detail: context.tr(
                  'Add your first product so buyers can find it.',
                ),
                action: _addButton(context),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: SliverList.builder(
                itemCount: listings.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: _addButton(context),
                      ),
                    );
                  }
                  return _listingCard(listings[index - 1]);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _addButton(BuildContext context) => FilledButton.icon(
    onPressed: _edit,
    icon: const Icon(Icons.add),
    label: Text(context.tr('Add listing')),
  );

  Widget _listingCard(Map<String, dynamic> listing) {
    final theme = Theme.of(context);
    final id = '${listing['id'] ?? listing['listingId'] ?? ''}';
    final status = '${listing['status'] ?? ''}';
    final price = "${listing['price'] ?? '—'} ${listing['currency'] ?? ''}"
        .trim();
    final stock =
        "${listing['availableQty'] ?? listing['quantity'] ?? '—'} ${listing['unit'] ?? ''}"
            .trim();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: theme.colorScheme.primaryContainer,
              foregroundColor: theme.colorScheme.primary,
              child: const Icon(Icons.eco_outlined),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${listing['title'] ?? listing['name'] ?? context.tr('Listing')}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Text(
                        price,
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        context.tr('Stock: {quantity}', {'quantity': stock}),
                      ),
                    ],
                  ),
                  if (status.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    FarmZStatusLabel(context.statusLabel(status)),
                  ],
                ],
              ),
            ),
            if (id.isNotEmpty)
              IconButton(
                tooltip: context.tr('Listing actions'),
                icon: const Icon(Icons.more_horiz),
                onPressed: () => _showListingActions(listing, id),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showListingActions(
    Map<String, dynamic> listing,
    String id,
  ) async {
    final action = await showModalBottomSheet<_ListingAction>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 480),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(sheetContext.tr('Edit listing')),
                onTap: () => Navigator.pop(sheetContext, _ListingAction.edit),
              ),
              ListTile(
                leading: const Icon(Icons.archive_outlined),
                title: Text(sheetContext.tr('Close listing')),
                onTap: () => Navigator.pop(sheetContext, _ListingAction.close),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == _ListingAction.edit) {
      await _edit(initial: listing, id: id);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.tr('Close listing?')),
        content: Text(
          dialogContext.tr('Buyers will no longer see this listing.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(dialogContext.tr('Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.tr('Close listing')),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) await _close(id);
  }

  Future<void> _edit({Map<String, dynamic>? initial, String? id}) async {
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(builder: (_) => _ListingEditor(initial: initial)),
    );
    if (result == null || !mounted) return;
    try {
      if (id == null) {
        await widget.marketplace.create(result);
      } else {
        await widget.marketplace.update(id, result);
      }
      if (mounted) await load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Could not save listing.'))),
        );
      }
    }
  }

  Future<void> _close(String id) async {
    try {
      await widget.marketplace.close(id);
      if (mounted) await load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Could not close listing.'))),
        );
      }
    }
  }
}

class _ListingsNotice extends StatelessWidget {
  const _ListingsNotice({
    required this.icon,
    required this.title,
    required this.action,
    this.detail,
  });

  final IconData icon;
  final String title;
  final String? detail;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.primary,
                child: Icon(icon, size: 28),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              if (detail case final message?) ...[
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              action,
            ],
          ),
        ),
      ),
    );
  }
}

class _ListingEditor extends StatefulWidget {
  const _ListingEditor({required this.initial});

  final Map<String, dynamic>? initial;

  @override
  State<_ListingEditor> createState() => _ListingEditorState();
}

class _ListingEditorState extends State<_ListingEditor> {
  final _form = GlobalKey<FormState>();
  late var _title =
      "${widget.initial?['title'] ?? widget.initial?['name'] ?? ''}";
  late var _quantity =
      "${widget.initial?['availableQty'] ?? widget.initial?['quantity'] ?? ''}";
  late var _price = "${widget.initial?['price'] ?? ''}";
  late var _currency = "${widget.initial?['currency'] ?? 'USD'}";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final creating = widget.initial == null;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(creating ? 'Create listing' : 'Edit listing')),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  context.tr('Product details'),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: _title,
                  maxLength: 200,
                  decoration: InputDecoration(
                    labelText: context.tr('Product title'),
                    prefixIcon: const Icon(Icons.eco_outlined),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? context.tr('Enter a name')
                      : null,
                  onSaved: (value) => _title = value!.trim(),
                ),
                const SizedBox(height: 20),
                Text(
                  context.tr('Price and stock'),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                if (creating)
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final currency in const ['USD', 'KHR'])
                        ChoiceChip(
                          label: Text(currency),
                          selected: currency == _currency,
                          onSelected: (_) =>
                              setState(() => _currency = currency),
                        ),
                    ],
                  ),
                if (creating) const SizedBox(height: 12),
                _numberField(
                  'Price ({currency})',
                  _price,
                  (value) => _price = value,
                ),
                const SizedBox(height: 12),
                _numberField(
                  'Available quantity',
                  _quantity,
                  (value) => _quantity = value,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    final form = _form.currentState!;
                    if (!form.validate()) return;
                    form.save();
                    Navigator.pop(context, {
                      'title': _title,
                      'availableQty': double.parse(_quantity),
                      'price': double.parse(_price),
                      'currency': _currency,
                    });
                  },
                  child: Text(
                    context.tr(creating ? 'Publish listing' : 'Save'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _numberField(
    String label,
    String initial,
    ValueChanged<String> save,
  ) => TextFormField(
    initialValue: initial,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(
      labelText: context.tr(label, {'currency': _currency}),
    ),
    validator: (value) {
      final number = double.tryParse(value?.trim() ?? '');
      return number == null || !number.isFinite || number < 0.01
          ? context.tr('Enter a number of at least 0.01.')
          : null;
    },
    onSaved: (value) => save(value!.trim()),
  );
}
