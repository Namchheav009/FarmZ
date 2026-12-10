import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.tr('My listings • LIVE'))),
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
        : RefreshIndicator(
            onRefresh: load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                FilledButton.icon(
                  onPressed: _edit,
                  icon: const Icon(Icons.add),
                  label: Text(context.tr('Add listing')),
                ),
                const SizedBox(height: 16),
                ...listings.map((x) {
                  final id = '${x['id'] ?? x['listingId'] ?? ''}';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.eco_outlined),
                      ),
                      title: Text(
                        '${x['title'] ?? x['name'] ?? context.tr('Listing')}',
                      ),
                      subtitle: Text(
                        '${x['price'] ?? '—'} ${x['currency'] ?? ''}\n${x['availableQty'] ?? x['quantity'] ?? '—'} ${x['unit'] ?? ''} • ${context.statusLabel('${x['status'] ?? ''}')}',
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) => v == 'edit'
                            ? _edit(initial: x, id: id)
                            : _close(id),
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text(context.tr('Edit')),
                          ),
                          PopupMenuItem(
                            value: 'close',
                            child: Text(context.tr('Close listing')),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                if (listings.isEmpty)
                  ListTile(title: Text(context.tr('No listings available.'))),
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
    final currency = initial?['currency'] as String? ?? 'USD';
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(
          id == null
              ? context.tr('Create listing')
              : context.tr('Edit listing'),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: InputDecoration(
                  labelText: context.tr('Product title'),
                ),
              ),
              TextField(
                controller: qty,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: context.tr('Available quantity'),
                ),
              ),
              TextField(
                controller: price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: context.tr('Price ({currency})', {
                    'currency': currency,
                  }),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(context.tr('Cancel')),
          ),
          FilledButton(
            onPressed: () {
              final q = double.tryParse(qty.text),
                  p = double.tryParse(price.text);
              if (title.text.trim().isNotEmpty && q != null && p != null) {
                Navigator.pop(c, {
                  'title': title.text.trim(),
                  'availableQty': q,
                  'price': p,
                  'currency': currency,
                });
              }
            },
            child: Text(context.tr('Save')),
          ),
        ],
      ),
    );
    title.dispose();
    qty.dispose();
    price.dispose();
    if (result == null) return;
    try {
      if (id == null) {
        await widget.marketplace.create(result);
      } else {
        await widget.marketplace.update(id, result);
      }
      await load();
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
      await load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Could not close listing.'))),
        );
      }
    }
  }
}
