import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';

class Greet extends StatelessWidget {
  const Greet({super.key, required this.name});
  final String name;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        context.tr('Hello, {name} 👋', {'name': name}),
        style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
      ),
      Text(
        context.tr('It\'s a good day for farming'),
        style: const TextStyle(color: Color(0xff6b7280)),
      ),
    ],
  );
}

class TitleRow extends StatelessWidget {
  const TitleRow({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
  );
}

class Stat extends StatelessWidget {
  const Stat({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label, value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: const Color(0xff237a45)),
          Text(
            value,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
          ),
          Text(
            label,
            style: const TextStyle(color: Color(0xff6b7280), fontSize: 12),
          ),
        ],
      ),
    ),
  );
}

class Stats extends StatelessWidget {
  const Stats({
    super.key,
    required this.products,
    required this.orders,
    required this.sales,
  });
  final int products, orders;
  final double sales;
  @override
  Widget build(BuildContext context) => GridView.count(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    crossAxisCount: 2,
    crossAxisSpacing: 12,
    mainAxisSpacing: 12,
    childAspectRatio: 1.5,
    children: [
      Stat(
        label: context.tr('Active products'),
        value: '$products',
        icon: Icons.inventory_2_outlined,
      ),
      Stat(
        label: context.tr('Orders placed'),
        value: '$orders',
        icon: Icons.receipt_long_outlined,
      ),
      Stat(
        label: context.tr('Sales'),
        value: '\$${sales.toStringAsFixed(0)}',
        icon: Icons.trending_up,
      ),
      Stat(
        label: context.tr('Reports'),
        value: 'TEST',
        icon: Icons.verified_outlined,
      ),
    ],
  );
}
