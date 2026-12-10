import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../core/demo/demo_store.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/order_card.dart';
import 'dashboard_widgets.dart';

class FarmerDashboardPage extends StatelessWidget {
  const FarmerDashboardPage({
    super.key,
    required this.store,
    required this.onListings,
    required this.onOrders,
  });

  final DemoStore store;
  final VoidCallback onListings;
  final VoidCallback onOrders;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (_, _) {
      final requests = store.orders.where(
        (order) => order.status == DemoOrderStatus.requested,
      );
      final outstanding = store.orders
          .where(
            (order) =>
                order.status == DemoOrderStatus.delivered ||
                order.status == DemoOrderStatus.reported,
          )
          .fold<double>(0, (sum, order) => sum + order.total);
      final completed = store.orders
          .where((order) => order.status == DemoOrderStatus.completed)
          .length;
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DashboardOverview(
            mode: context.tr('DEMO MODE • Sample data'),
            sales: '\$${store.verifiedSales.toStringAsFixed(2)}',
            onListings: onListings,
            onOrders: onOrders,
          ),
          const SizedBox(height: 22),
          DashboardMetrics(
            metrics: [
              (
                label: context.tr('Active products'),
                value:
                    '${store.products.where((product) => product.stock > 0).length}',
                icon: CupertinoIcons.cube_box,
              ),
              (
                label: context.tr('New requests'),
                value: '${requests.length}',
                icon: CupertinoIcons.tray,
              ),
              (
                label: context.tr('Total orders'),
                value: '${store.orders.length}',
                icon: CupertinoIcons.doc_text,
              ),
              (
                label: context.tr('Awaiting delivery'),
                value:
                    '${store.orders.where((order) => order.status == DemoOrderStatus.accepted).length}',
                icon: CupertinoIcons.cube_box,
              ),
              (
                label: context.tr('Completed orders'),
                value: '$completed',
                icon: CupertinoIcons.check_mark_circled,
              ),
              (
                label: context.tr('Outstanding TEST payments'),
                value: '\$${outstanding.toStringAsFixed(2)}',
                icon: CupertinoIcons.clock,
              ),
            ],
          ),
          const SizedBox(height: 24),
          TitleRow(text: context.tr('New requests')),
          const SizedBox(height: 10),
          if (requests.isEmpty)
            Card(child: ListTile(title: Text(context.tr('No new requests.')))),
          for (final order in requests)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OrderCard(
                order: order,
                action: Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => store.decline(order),
                      child: Text(context.tr('Decline')),
                    ),
                    FilledButton(
                      onPressed: () => store.accept(order),
                      child: Text(context.tr('Accept')),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          TitleRow(text: context.tr('Recent orders')),
          const SizedBox(height: 10),
          if (store.orders.isEmpty)
            Card(child: ListTile(title: Text(context.tr('No orders yet.')))),
          for (final order in store.orders.reversed.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OrderCard(order: order),
            ),
        ],
      );
    },
  );
}

class SalesPage extends StatelessWidget {
  const SalesPage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (_, child) => ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TitleRow(text: context.tr('Sales summary')),
        const SizedBox(height: 16),
        Stats(
          products: store.products.where((product) => product.stock > 0).length,
          orders: store.orders.length,
          sales: store.verifiedSales,
        ),
        const SizedBox(height: 20),
        ...store.orders.map(
          (o) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OrderCard(
              order: o,
              action: o.status == DemoOrderStatus.accepted
                  ? IconButton(
                      tooltip: context.tr('Confirm delivery'),
                      onPressed: () =>
                          store.confirmDelivery(o, DemoRole.farmer, o.quantity),
                      icon: const Icon(Icons.local_shipping_outlined),
                    )
                  : null,
            ),
          ),
        ),
      ],
    ),
  );
}
