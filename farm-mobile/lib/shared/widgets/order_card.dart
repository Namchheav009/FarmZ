import 'package:flutter/material.dart';

import '../../core/demo/demo_store.dart';

String orderStatus(DemoOrderStatus s) => switch (s) {
  DemoOrderStatus.requested => 'រង់ចាំការទទួល',
  DemoOrderStatus.accepted => 'បានទទួល',
  DemoOrderStatus.delivered => 'រង់ចាំទូទាត់',
  DemoOrderStatus.reported => 'រង់ចាំផ្ទៀងផ្ទាត់',
  DemoOrderStatus.completed => 'បានបញ្ចប់',
  DemoOrderStatus.declined => 'បានបដិសេធ',
};

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, this.action});
  final DemoOrder order;
  final Widget? action;
  @override
  Widget build(BuildContext c) => Card(
    child: ListTile(
      leading: const CircleAvatar(
        backgroundColor: Color(0xffe8f5e9),
        child: Icon(Icons.receipt_long, color: Color(0xff237a45)),
      ),
      title: Text(
        '${order.product.title} • ${order.quantity.toStringAsFixed(0)} ${order.product.unit}',
      ),
      subtitle: Text('${order.id}\n${orderStatus(order.status)}'),
      isThreeLine: true,
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '\$${order.total.toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          ...(action == null ? const <Widget>[] : <Widget>[action!]),
        ],
      ),
    ),
  );
}
