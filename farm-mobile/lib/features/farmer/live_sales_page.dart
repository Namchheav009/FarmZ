import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../data/repositories/marketplace_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/payment_dashboard_repository.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/farmz_brand.dart';

class LiveSalesPage extends StatefulWidget {
  const LiveSalesPage({
    super.key,
    required this.dashboard,
    required this.marketplace,
    required this.orders,
    required this.active,
    required this.onListings,
    required this.onOrders,
  });

  final DashboardRepository dashboard;
  final MarketplaceRepository marketplace;
  final OrderRepository orders;
  final bool active;
  final VoidCallback onListings;
  final VoidCallback onOrders;

  @override
  State<LiveSalesPage> createState() => _LiveSalesPageState();
}

class _LiveSalesPageState extends State<LiveSalesPage> {
  bool busy = false;
  Map<String, dynamic>? sales;
  List<Map>? listings;
  List<Map>? orders;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void didUpdateWidget(covariant LiveSalesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) load();
  }

  Future<T?> _read<T>(Future<T> Function() fetch) async {
    try {
      return await fetch();
    } catch (_) {
      return null;
    }
  }

  Future<void> load() async {
    if (busy) return;
    setState(() => busy = true);
    final (nextSales, nextListings, nextOrders) = await (
      _read(
        () async =>
            (await widget.dashboard.farmerSales()).data as Map<String, dynamic>,
      ),
      _read(
        () async => ((await widget.marketplace.mine()).data as List)
            .whereType<Map>()
            .toList(),
      ),
      _read(
        () async => ((await widget.orders.list()).data as List)
            .whereType<Map>()
            .toList(),
      ),
    ).wait;
    if (!mounted) return;
    setState(() {
      sales = nextSales;
      listings = nextListings;
      orders = nextOrders;
      busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = listings?.where((item) => item['status'] == 'ACTIVE');
    final pending = orders?.where(
      (order) => const {
        'REQUESTED',
        'ACCEPTED',
        'AWAITING_PAYMENT',
      }.contains(order['status']),
    );
    final recent = sales?['recentTransactions'];
    final transactions = recent is List ? recent.whereType<Map>() : null;
    final hasError = sales == null || listings == null || orders == null;

    return RefreshIndicator(
      onRefresh: load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          FarmZCover(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('Verified TEST sales')),
                const SizedBox(height: 4),
                Text(
                  "${sales?['verifiedSales'] ?? '—'}",
                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(color: Colors.white24),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 24,
                  runSpacing: 12,
                  children: [
                    _metric(
                      context.tr('Outstanding TEST payments'),
                      sales?['outstandingPayments'],
                    ),
                    _metric(
                      context.tr('Completed orders'),
                      sales?['completedOrders'],
                    ),
                    _metric(context.tr('Active listings'), active?.length),
                  ],
                ),
              ],
            ),
          ),
          if (busy) const LinearProgressIndicator(),
          if (!busy && hasError)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Card(
                child: ListTile(
                  title: Text(
                    context.tr('Some dashboard data could not be loaded.'),
                  ),
                  trailing: TextButton(
                    onPressed: load,
                    child: Text(context.tr('Retry')),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 20),
          _section('Needs attention', 'View orders', widget.onOrders),
          if (pending != null)
            Card(
              child: Column(
                children: [
                  if (pending.isEmpty)
                    ListTile(
                      title: Text(context.tr('No orders need attention.')),
                    ),
                  for (final order in pending.take(4))
                    _orderRow(order, order['id'] ?? order['orderId']),
                ],
              ),
            ),
          const SizedBox(height: 20),
          _section('Stock', 'View listings', widget.onListings),
          if (active != null)
            Card(
              child: Column(
                children: [
                  if (active.isEmpty)
                    ListTile(title: Text(context.tr('No listings available.'))),
                  for (final item in active.take(4))
                    ListTile(
                      onTap: widget.onListings,
                      leading: const Icon(Icons.eco_outlined),
                      title: Text("${item['title'] ?? context.tr('Listing')}"),
                      subtitle: Text(
                        context.tr('Stock: {quantity}', {
                          'quantity':
                              "${item['availableQty'] ?? '—'} ${item['unit'] ?? ''}"
                                  .trim(),
                        }),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                    ),
                ],
              ),
            ),
          if (transactions != null) ...[
            const SizedBox(height: 20),
            TitleRow(text: context.tr('Recent orders')),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  if (transactions.isEmpty)
                    ListTile(title: Text(context.tr('No orders yet.'))),
                  for (final transaction in transactions.take(5))
                    _orderRow(transaction, transaction['orderId']),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _section(String title, String action, VoidCallback onPressed) => Row(
    children: [
      Expanded(child: TitleRow(text: context.tr(title))),
      TextButton(onPressed: onPressed, child: Text(context.tr(action))),
    ],
  );

  Widget _metric(String label, Object? value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label),
      Text(
        '${value ?? '—'}',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ],
  );

  Widget _orderRow(Map order, Object? id) {
    final amount = order['amount'] ?? order['finalTotal'];
    return ListTile(
      onTap: widget.onOrders,
      title: Text(
        context.tr('Order {id}', {'id': id ?? '—'}),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(context.statusLabel("${order['status'] ?? ''}")),
      trailing: amount == null
          ? const Icon(Icons.chevron_right)
          : Text("$amount ${order['currency'] ?? ''}".trim()),
    );
  }
}
