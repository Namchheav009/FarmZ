import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../data/repositories/marketplace_repository.dart';
import '../../data/repositories/order_repository.dart';

class LiveMarketplacePage extends StatefulWidget {
  const LiveMarketplacePage({
    super.key,
    required this.marketplace,
    required this.orders,
  });
  final MarketplaceRepository marketplace;
  final OrderRepository orders;

  @override
  State<LiveMarketplacePage> createState() => _LiveMarketplacePageState();
}

class _LiveMarketplacePageState extends State<LiveMarketplacePage> {
  final _search = TextEditingController();
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await widget.marketplace.browse(
        query: _search.text.trim(),
      );
      final data = response.data;
      final raw = data is List
          ? data
          : data is Map
          ? (data['content'] ?? data['items'] ?? data['data'] ?? [])
          : [];
      if (raw is! List)
        throw const FormatException('Unexpected listings response');
      if (mounted)
        setState(
          () => _items = raw
              .whereType<Map>()
              .map((x) => Map<String, dynamic>.from(x))
              .toList(),
        );
    } catch (_) {
      if (mounted)
        setState(
          () => _error =
              'Could not load listings. Check your connection and retry.',
        );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Marketplace • LIVE')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _search,
            onSubmitted: (_) => _load(),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Search listings',
              suffixIcon: IconButton(
                icon: const Icon(Icons.search),
                onPressed: _load,
              ),
            ),
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!),
                      TextButton(onPressed: _load, child: const Text('Retry')),
                    ],
                  ),
                )
              : _items.isEmpty
              ? const Center(child: Text('No listings found.'))
              : ListView.builder(
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    final id = (item['id'] ?? item['listingId'] ?? '')
                        .toString();
                    final name =
                        (item['title'] ??
                                item['name'] ??
                                item['productName'] ??
                                'Listing')
                            .toString();
                    final image =
                        item['imageUrl'] ??
                        item['image'] ??
                        item['thumbnailUrl'];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: image is String && image.isNotEmpty
                            ? SizedBox(
                                width: 52,
                                height: 52,
                                child: Image.network(
                                  image,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      const Icon(Icons.eco),
                                ),
                              )
                            : const Icon(Icons.eco),
                        title: Text(name),
                        subtitle: Text(
                          '${item['price'] ?? '—'} ${item['currency'] ?? ''} • ${item['quantity'] ?? item['availableQty'] ?? '—'} ${item['unit'] ?? ''}\n${item['location'] ?? ''}',
                        ),
                        isThreeLine: true,
                        trailing: FilledButton(
                          onPressed: id.isEmpty
                              ? null
                              : () => _request(id, name),
                          child: const Text('Order'),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    ),
  );

  Future<void> _request(String id, String name) async {
    final quantity = TextEditingController(text: '1');
    final amount = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Request $name'),
        content: TextField(
          controller: quantity,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Quantity'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, double.tryParse(quantity.text)),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
    quantity.dispose();
    if (amount == null || amount <= 0 || !mounted) return;
    try {
      await widget.orders.create(id, amount);
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order request submitted.')),
        );
    } on DioException catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Order request failed (${error.response?.statusCode ?? 'network error'}).',
            ),
          ),
        );
    }
  }
}
