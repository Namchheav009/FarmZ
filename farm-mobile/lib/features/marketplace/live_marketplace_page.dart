import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/farmz_brand.dart';
import 'order_quantity_dialog.dart';
import '../../data/repositories/marketplace_repository.dart';
import '../../data/repositories/order_repository.dart';

class LiveMarketplacePage extends StatefulWidget {
  const LiveMarketplacePage({
    super.key,
    required this.marketplace,
    required this.orders,
    this.acceptedOrders = 0,
    this.onOrders,
  });
  final MarketplaceRepository marketplace;
  final OrderRepository orders;
  final int acceptedOrders;
  final VoidCallback? onOrders;

  @override
  State<LiveMarketplacePage> createState() => _LiveMarketplacePageState();
}

class _LiveMarketplacePageState extends State<LiveMarketplacePage> {
  final _search = TextEditingController();
  bool _loading = true;
  bool _hasMore = false;
  bool _requesting = false;
  int _page = 0;
  int _loadVersion = 0;
  String _query = '';
  String? _category;
  bool _availableOnly = false;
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

  Future<void> _load({bool more = false}) async {
    if (more && _loading) return;
    final version = ++_loadVersion;
    final page = more ? _page + 1 : 0;
    if (!more) _query = _search.text.trim();
    setState(() {
      _loading = true;
      _error = null;
      if (!more) {
        _items = [];
        _hasMore = false;
      }
    });
    try {
      final response = await widget.marketplace.browse(
        query: _query,
        category: _category,
        availableOnly: _availableOnly,
        page: page,
      );
      final data = response.data;
      final raw = data is List
          ? data
          : data is Map
          ? (data['content'] ?? data['items'] ?? data['data'] ?? [])
          : [];
      if (raw is! List) {
        throw const FormatException('Unexpected listings response');
      }
      if (mounted && version == _loadVersion) {
        final results = raw.whereType<Map>().map(Map<String, dynamic>.from);
        setState(() {
          _items = [if (more) ..._items, ...results];
          _page = page;
          _hasMore = data is Map && data['last'] == false && raw.isNotEmpty;
        });
      }
    } catch (_) {
      if (mounted && version == _loadVersion) {
        setState(
          () => _error =
              'Could not load listings. Check your connection and retry.',
        );
      }
    } finally {
      if (mounted && version == _loadVersion) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            context.tr('What’s fresh this week'),
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _search,
            onSubmitted: (_) => _load(),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: context.tr('Search listings'),
              prefixIcon: IconButton(
                tooltip: context.tr('Search listings'),
                icon: const Icon(Icons.search),
                onPressed: _load,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                for (final category in <String?>[
                  null,
                  'Fruit',
                  'Rice',
                  'Vegetables',
                ])
                  ChoiceChip(
                    label: Text(context.tr(category ?? 'All')),
                    selected: _category == category,
                    showCheckmark: false,
                    onSelected: (selected) {
                      if (!selected) return;
                      _category = category;
                      _load();
                    },
                  ),
                FilterChip(
                  label: Text(context.tr('In stock')),
                  selected: _availableOnly,
                  onSelected: (selected) {
                    _availableOnly = selected;
                    _load();
                  },
                ),
              ],
            ),
          ),
          if (widget.acceptedOrders > 0 && widget.onOrders != null) ...[
            const SizedBox(height: 12),
            Material(
              color: FarmZCover.background,
              borderRadius: BorderRadius.circular(14),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                onTap: widget.onOrders,
                textColor: FarmZCover.foreground,
                iconColor: FarmZCover.foreground,
                leading: const Icon(Icons.local_shipping_outlined),
                title: Text(context.tr('Review accepted orders')),
                subtitle: Text(
                  context.tr('Accepted orders: {count}', {
                    'count': widget.acceptedOrders,
                  }),
                ),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            context.tr('Products: {count}', {'count': _items.length}),
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (_loading && _items.isEmpty)
            const Center(child: CircularProgressIndicator())
          else if (_error != null && _items.isEmpty) ...[
            Text(context.tr(_error!)),
            OutlinedButton(onPressed: _load, child: Text(context.tr('Retry'))),
          ] else if (_items.isEmpty)
            Text(context.tr('No listings found.'))
          else ...[
            ProduceGrid(
              count: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                final id = (item['id'] ?? item['listingId'] ?? '').toString();
                final name =
                    (item['title'] ??
                            item['name'] ??
                            item['productName'] ??
                            context.tr('Listing'))
                        .toString();
                final image =
                    item['imageUrl'] ?? item['image'] ?? item['thumbnailUrl'];
                final quantity = item['quantity'] ?? item['availableQty'];
                final unit = item['unit'] ?? '';
                final available = double.tryParse('$quantity') ?? 0;
                return ListingCard(
                  title: name,
                  detail:
                      [
                            item['farmerName'] ?? item['farmerEmail'],
                            item['location'],
                          ]
                          .whereType<String>()
                          .where((part) => part.isNotEmpty)
                          .join(' · '),
                  price: [
                    "${item['price'] ?? '—'} ${item['currency'] ?? ''}".trim(),
                    if ('$unit'.isNotEmpty) '$unit',
                  ].join(' / '),
                  stock: context.tr('Stock: {quantity}', {
                    'quantity': '${quantity ?? '—'} $unit'.trim(),
                  }),
                  imageUrl: image is String ? image : null,
                  actionLabel: context.tr('Order'),
                  showAction: false,
                  onAction: id.isEmpty || available <= 0 || _requesting
                      ? null
                      : () => _request(id, name, available, '$unit'),
                );
              },
            ),
            if (_hasMore) ...[
              const SizedBox(height: 12),
              if (_error != null) Text(context.tr(_error!)),
              OutlinedButton(
                onPressed: _loading ? null : () => _load(more: true),
                child: Text(context.tr(_error == null ? 'Load more' : 'Retry')),
              ),
              if (_loading) const LinearProgressIndicator(),
            ],
          ],
        ],
      ),
    ),
  );

  Future<void> _request(
    String id,
    String name,
    double stock,
    String unit,
  ) async {
    if (_requesting) return;
    setState(() => _requesting = true);
    try {
      final amount = await showOrderQuantityDialog(context, name, unit, stock);
      if (amount == null || !mounted) return;
      await widget.orders.create(id, amount);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Order request submitted.'))),
        );
      }
    } on DioException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('Order request failed ({reason}).', {
                'reason':
                    error.response?.statusCode ?? context.tr('network error'),
              }),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }
}
