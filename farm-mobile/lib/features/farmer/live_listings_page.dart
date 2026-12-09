import 'package:flutter/material.dart';

import '../../data/repositories/marketplace_repository.dart';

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
      final d = (await widget.marketplace.browse()).data;
      final a = d is List
          ? d
          : d is Map
          ? (d['content'] ?? d['items'] ?? [])
          : [];
      if (a is! List) throw const FormatException();
      if (mounted)
        setState(
          () => listings = a
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList(),
        );
    } catch (_) {
      if (mounted) setState(() => error = 'Could not load your listings.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('My listings • LIVE'),
      actions: [IconButton(onPressed: _edit, icon: const Icon(Icons.add))],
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
        : RefreshIndicator(
            onRefresh: load,
            child: ListView(
              children: [
                ...listings.map((x) {
                  final id = '${x['id'] ?? x['listingId'] ?? ''}';
                  return ListTile(
                    title: Text('${x['title'] ?? x['name'] ?? 'Listing'}'),
                    subtitle: Text(
                      '${x['price'] ?? '—'} • ${x['availableQty'] ?? x['quantity'] ?? '—'} ${x['unit'] ?? ''} • ${x['status'] ?? ''}',
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) =>
                          v == 'edit' ? _edit(initial: x, id: id) : _close(id),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(
                          value: 'close',
                          child: Text('Close listing'),
                        ),
                      ],
                    ),
                  );
                }),
                if (listings.isEmpty)
                  const ListTile(title: Text('No listings available.')),
              ],
            ),
          ),
  );
  Future<void> _edit({Map<String, dynamic>? initial, String? id}) async {
    final title = TextEditingController(
      text: '${initial?['title'] ?? initial?['name'] ?? ''}',
    );
    final qty = TextEditingController(
      text: '${initial?['availableQty'] ?? initial?['quantity'] ?? ''}',
    );
    final price = TextEditingController(text: '${initial?['price'] ?? ''}');
    final unit = TextEditingController(text: '${initial?['unit'] ?? ''}');
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(id == null ? 'Create listing' : 'Edit listing'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Product title'),
              ),
              TextField(
                controller: qty,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Available quantity',
                ),
              ),
              TextField(
                controller: price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Price'),
              ),
              TextField(
                controller: unit,
                decoration: const InputDecoration(labelText: 'Unit'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final q = double.tryParse(qty.text),
                  p = double.tryParse(price.text);
              if (title.text.trim().isNotEmpty && q != null && p != null)
                Navigator.pop(c, {
                  'title': title.text.trim(),
                  'availableQty': q,
                  'price': p,
                  'unit': unit.text.trim(),
                });
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    title.dispose();
    qty.dispose();
    price.dispose();
    unit.dispose();
    if (result == null) return;
    try {
      if (id == null) {
        await widget.marketplace.create(result);
      } else {
        await widget.marketplace.update(id, result);
      }
      await load();
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save listing.')),
        );
    }
  }

  Future<void> _close(String id) async {
    try {
      await widget.marketplace.close(id);
      await load();
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not close listing.')),
        );
    }
  }
}
