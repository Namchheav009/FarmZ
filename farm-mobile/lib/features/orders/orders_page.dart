import 'package:flutter/material.dart';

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
            'ការបញ្ជាទិញរបស់ខ្ញុំ',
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
    if (order.status != DemoOrderStatus.delivered) return null;
    return TextButton(
      onPressed: () {
        final controller = TextEditingController(text: 'TEST-KHQR-001');
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('រាយការណ៍ការទូទាត់ TEST'),
            content: TextField(
              controller: controller,
              decoration: const InputDecoration(labelText: 'លេខយោង'),
            ),
            actions: [
              FilledButton(
                onPressed: () {
                  store.reportPayment(order, controller.text);
                  Navigator.pop(context);
                },
                child: const Text('រាយការណ៍'),
              ),
            ],
          ),
        );
      },
      child: const Text('ទូទាត់ TEST'),
    );
  }
}
