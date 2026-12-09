import 'package:flutter/material.dart';

import '../../core/demo/demo_store.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/order_card.dart';

class FarmerDashboardPage extends StatelessWidget {
  const FarmerDashboardPage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (_, child) => ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Greet(name: 'សុខា'),
        const SizedBox(height: 20),
        Stats(
          products: 3,
          orders: store.orders.length,
          sales: store.verifiedSales,
        ),
        const SizedBox(height: 24),
        const TitleRow(text: 'សំណើថ្មី'),
        const SizedBox(height: 12),
        ...store.orders
            .where((o) => o.status == DemoOrderStatus.requested)
            .map(
              (o) => OrderCard(
                order: o,
                action: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => store.decline(o),
                      icon: const Icon(Icons.close),
                    ),
                    IconButton(
                      onPressed: () => store.accept(o),
                      icon: const Icon(Icons.check, color: Colors.green),
                    ),
                  ],
                ),
              ),
            ),
      ],
    ),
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
        const TitleRow(text: 'សង្ខេបការលក់'),
        const SizedBox(height: 16),
        Stats(
          products: 3,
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
