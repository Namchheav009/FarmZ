import 'package:flutter/material.dart';

import '../../data/repositories/profile_repository.dart';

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
    setState(() => busy = true);
    try {
      final d = (await widget.profiles.me()).data;
      if (d is Map) user = Map<String, dynamic>.from(d);
    } catch (_) {
      error = 'Could not load profile.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Profile • LIVE'),
      actions: [IconButton(onPressed: load, icon: const Icon(Icons.refresh))],
    ),
    body: busy
        ? const Center(child: CircularProgressIndicator())
        : error != null
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(error!),
                TextButton(onPressed: load, child: const Text('Retry')),
              ],
            ),
          )
        : ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                '${user['name'] ?? user['fullName'] ?? 'Account'}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text('${user['email'] ?? ''}'),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _edit,
                icon: const Icon(Icons.edit),
                label: const Text('Edit profile'),
              ),
              if (widget.farmer)
                FilledButton.tonal(
                  onPressed: _farmerProfile,
                  child: const Text('Farmer details'),
                ),
            ],
          ),
  );
  Future<void> _edit() async {
    final name = TextEditingController(
      text: '${user['name'] ?? user['fullName'] ?? ''}',
    );
    final phone = TextEditingController(text: '${user['phone'] ?? ''}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Update profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: phone,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await widget.profiles.updateUser({
          'name': name.text.trim(),
          'phone': phone.text.trim(),
        });
        await load();
      } catch (_) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile update failed.')),
          );
      }
    }
    name.dispose();
    phone.dispose();
  }

  Future<void> _farmerProfile() async {
    final farm = TextEditingController(text: '${user['farmName'] ?? ''}');
    final loc = TextEditingController(text: '${user['location'] ?? ''}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Farmer details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: farm,
              decoration: const InputDecoration(labelText: 'Farm name'),
            ),
            TextField(
              controller: loc,
              decoration: const InputDecoration(labelText: 'Location'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await widget.profiles.saveFarmerProfile(
          farm.text.trim(),
          loc.text.trim(),
        );
        await load();
      } catch (_) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Farmer profile update failed.')),
          );
      }
    }
    farm.dispose();
    loc.dispose();
  }
}
