import 'package:flutter/cupertino.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../data/repositories/profile_repository.dart';
import '../../shared/widgets/farmz_brand.dart';

class LiveProfilePage extends StatefulWidget {
  const LiveProfilePage({
    super.key,
    required this.profiles,
    required this.farmer,
  });
  final ProfileRepository profiles;
  final bool farmer;
  @override
  State<LiveProfilePage> createState() => _LiveProfilePageState();
}

class _LiveProfilePageState extends State<LiveProfilePage> {
  bool busy = true;
  String? error;
  Map<String, dynamic> user = {};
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
      final d = (await widget.profiles.me()).data;
      user = Map<String, dynamic>.from(d as Map);
      final id = user['id'] as String;
      try {
        final response = widget.farmer
            ? await widget.profiles.farmerProfile(id)
            : await widget.profiles.buyerProfile(id);
        user.addAll(Map<String, dynamic>.from(response.data as Map));
      } on DioException catch (error) {
        if (error.response?.statusCode != 404) rethrow;
      }
    } catch (_) {
      error = 'Could not load profile.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.tr('Profile • LIVE')),
      actions: [
        IconButton(
          tooltip: context.tr('Refresh'),
          onPressed: load,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: busy
        ? const Center(child: CircularProgressIndicator())
        : error != null
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.tr(error!)),
                TextButton(onPressed: load, child: Text(context.tr('Retry'))),
              ],
            ),
          )
        : ListView(
            padding: const EdgeInsets.all(20),
            children: [
              FarmZProfileCover(
                name:
                    '${user[widget.farmer ? 'farmName' : 'buyerName'] ?? context.tr('Account')}',
                detail: '${user['email'] ?? ''}',
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      onTap: _edit,
                      leading: const Icon(CupertinoIcons.pencil),
                      title: Text(context.tr('Edit profile')),
                      trailing: const Icon(
                        CupertinoIcons.chevron_forward,
                        size: 15,
                      ),
                    ),
                    const Divider(height: 1, indent: 56),
                    const FarmLanguageTile(),
                    const Divider(height: 1, indent: 56),
                    const FarmZAboutTile(),
                  ],
                ),
              ),
            ],
          ),
  );

  Future<void> _edit() async {
    var name = '${user[widget.farmer ? 'farmName' : 'buyerName'] ?? ''}';
    var details = '${user[widget.farmer ? 'location' : 'buyerType'] ?? ''}';
    final form = GlobalKey<FormState>();
    final changes = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('Edit profile')),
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
