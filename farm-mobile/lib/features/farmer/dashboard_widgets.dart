import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../shared/widgets/farmz_brand.dart';

class DashboardOverview extends StatelessWidget {
  const DashboardOverview({
    super.key,
    required this.mode,
    required this.sales,
    required this.onListings,
    required this.onOrders,
    this.onRefresh,
  });

  final String mode;
  final String sales;
  final VoidCallback onListings;
  final VoidCallback onOrders;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FarmZCover(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mode,
                      style: const TextStyle(color: Color(0xffdceee4)),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.tr('Verified TEST sales'),
                      style: const TextStyle(color: Color(0xffdceee4)),
                    ),
                    Text(
                      sales,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              if (onRefresh != null)
                IconButton(
                  tooltip: context.tr('Refresh'),
                  onPressed: onRefresh,
                  color: Colors.white,
                  icon: const Icon(CupertinoIcons.arrow_clockwise),
                )
              else
                Image.asset('assets/farmz-mark.png', width: 48, height: 48),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(CupertinoIcons.cube_box),
                title: Text(context.tr('View listings')),
                trailing: const Icon(CupertinoIcons.chevron_forward, size: 16),
                onTap: onListings,
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: const Icon(CupertinoIcons.doc_text),
                title: Text(context.tr('View orders')),
                trailing: const Icon(CupertinoIcons.chevron_forward, size: 16),
                onTap: onOrders,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DashboardMetrics extends StatelessWidget {
  const DashboardMetrics({super.key, required this.metrics});

  final List<({String label, String value, IconData icon})> metrics;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final columns =
            constraints.maxWidth < 330 ||
                MediaQuery.textScalerOf(context).scale(14) > 20
            ? 1
            : 2;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final metric in metrics)
              SizedBox(
                width: width,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          metric.icon,
                          size: 21,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          metric.value,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          metric.label,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
