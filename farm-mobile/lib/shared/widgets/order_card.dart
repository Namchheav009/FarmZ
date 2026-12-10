import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../core/demo/demo_store.dart';
import 'farmz_brand.dart';

String orderStatus(BuildContext context, DemoOrderStatus s) => switch (s) {
  DemoOrderStatus.requested => context.tr('Awaiting acceptance'),
  DemoOrderStatus.accepted => context.tr('Accepted'),
  DemoOrderStatus.delivered => context.tr('Awaiting payment'),
  DemoOrderStatus.reported => context.tr('Awaiting verification'),
  DemoOrderStatus.completed => context.tr('Completed'),
  DemoOrderStatus.declined => context.tr('Declined'),
};

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, this.action});
  final DemoOrder order;
  final Widget? action;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.primary,
                  child: const Icon(Icons.receipt_long_outlined),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.demoText(order.product.title),
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        '${order.id} · ${order.quantity.toStringAsFixed(0)} ${context.demoText(order.product.unit)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 4),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FarmZStatusLabel(orderStatus(context, order.status)),
                Text(
                  '\$${order.total.toStringAsFixed(2)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (action != null)
              Align(alignment: AlignmentDirectional.centerEnd, child: action),
          ],
        ),
      ),
    );
  }
}
