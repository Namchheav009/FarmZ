import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../data/repositories/marketplace_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/payment_dashboard_repository.dart';
import '../../shared/widgets/common_widgets.dart';
import 'dashboard_widgets.dart';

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
    final activeListings = listings
        ?.where((listing) => listing['status'] == 'ACTIVE')
        .length;
    final requests = orders
        ?.where((order) => order['status'] == 'REQUESTED')
        .length;
    final recent = sales?['recentTransactions'];
    final transactions = recent is List ? recent.whereType<Map>() : null;
    final hasError = sales == null || listings == null || orders == null;

    return RefreshIndicator(
      onRefresh: load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          DashboardOverview(
            mode: context.tr('LIVE MODE'),
            sales: '${sales?['verifiedSales'] ?? '—'}',
            onListings: widget.onListings,
            onOrders: widget.onOrders,
            onRefresh: load,
          ),
          const SizedBox(height: 16),
          if (busy) const LinearProgressIndicator(),
          if (!busy && hasError)
            Card(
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
          const SizedBox(height: 8),
          DashboardMetrics(
            metrics: [
              (
                label: context.tr('Active listings'),
                value: '${activeListings ?? '—'}',
                icon: CupertinoIcons.cube_box,
              ),
              (
                label: context.tr('New requests'),
                value: '${requests ?? '—'}',
                icon: CupertinoIcons.tray,
              ),
              (
                label: context.tr('Total orders'),
                value: '${orders?.length ?? '—'}',
                icon: CupertinoIcons.doc_text,
              ),
              (
                label: context.tr('Awaiting delivery'),
                value:
                    '${orders?.where((order) => order['status'] == 'ACCEPTED').length ?? '—'}',
                icon: CupertinoIcons.cube_box,
              ),
              (
                label: context.tr('Completed orders'),
                value: '${sales?['completedOrders'] ?? '—'}',
                icon: CupertinoIcons.check_mark_circled,
              ),
              (
                label: context.tr('Outstanding TEST payments'),
                value: '${sales?['outstandingPayments'] ?? '—'}',
                icon: CupertinoIcons.clock,
              ),
            ],
          ),
          const SizedBox(height: 24),
          TitleRow(text: context.tr('Recent orders')),
          const SizedBox(height: 10),
          if (transactions != null)
            Card(
              child: Column(
                children: [
                  if (transactions.isEmpty)
                    ListTile(title: Text(context.tr('No orders yet.'))),
                  for (final transaction in transactions.take(5))
                    ListTile(
                      title: Text(
                        context.tr('Order {id}', {
                          'id': transaction['orderId'] ?? '—',
                        }),
                      ),
                      subtitle: Text(
                        context.statusLabel('${transaction['status'] ?? ''}'),
                      ),
                      trailing: transaction['amount'] == null
                          ? null
                          : Text(
                              "${transaction['amount']} ${transaction['currency'] ?? ''}"
                                  .trim(),
                            ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
