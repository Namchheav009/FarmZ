import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../core/demo/demo_store.dart';
import '../../shared/widgets/order_card.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key, required this.store});
  final DemoStore store;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (_, child) {
      final orders = store.orders;
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            context.tr('My orders'),
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...orders.map(
            (o) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OrderCard(order: o, action: _action(context, o)),
            ),
          ),
        ],
      );
    },
  );

  Widget? _action(BuildContext context, DemoOrder order) {
    if (store.activeRole != DemoRole.buyer ||
        order.status != DemoOrderStatus.delivered) {
      return null;
    }
    return TextButton(
      onPressed: () {
        final controller = TextEditingController(text: 'TEST-KHQR-001');
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(context.tr('Report TEST payment')),
            content: TextField(
              controller: controller,
              decoration: InputDecoration(labelText: context.tr('Reference')),
            ),
            actions: [
              FilledButton(
                onPressed: () {
                  store.reportPayment(order, controller.text);
                  Navigator.pop(context);
                },
                child: Text(context.tr('Report')),
              ),
            ],
          ),
        );
      },
      child: Text(context.tr('TEST payment')),
    );
  }
}
