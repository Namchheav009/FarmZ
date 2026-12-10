import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../core/demo/demo_store.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onRequest,
  });
  final DemoProduct product;
  final VoidCallback onRequest;
  @override
  Widget build(BuildContext context) => ListingCard(
    title: context.demoText(product.title),
    detail: [
      context.demoText(product.farmer),
      context.demoText(product.location),
    ].join(' • '),
    price:
        '\$${product.price.toStringAsFixed(2)} / ${context.demoText(product.unit)}',
    stock: context.tr('Stock: {quantity}', {
      'quantity': product.stock.toStringAsFixed(0),
    }),
    actionLabel: context.tr('Request'),
    onAction: product.stock > 0 ? onRequest : null,
    imageAsset: product.photo,
  );
}

class ListingCard extends StatelessWidget {
  const ListingCard({
    super.key,
    required this.title,
    required this.detail,
    required this.price,
    required this.stock,
    required this.actionLabel,
    required this.onAction,
    this.showAction = true,
    this.imageUrl,
    this.imageAsset,
  });

  final String title;
  final String detail;
  final String price;
  final String stock;
  final String actionLabel;
  final VoidCallback? onAction;
  final bool showAction;
  final String? imageUrl;
  final String? imageAsset;

  Widget _photo(BuildContext context) {
    final theme = Theme.of(context);
    final placeholder = ColoredBox(
      color: theme.colorScheme.primaryContainer,
      child: Icon(
        CupertinoIcons.leaf_arrow_circlepath,
        color: theme.colorScheme.primary,
      ),
    );
    final asset = imageAsset;
    final url = imageUrl;
    if (asset != null) {
      return Image.asset(asset, fit: BoxFit.cover, excludeFromSemantics: true);
    }
    if (url == null || url.isEmpty) return placeholder;
    return Image.network(
      url,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => placeholder,
    );
  }

  Future<void> _showDetails(BuildContext context) async {
    final request = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text(context.tr('Listing'))),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio: 1.4,
                      child: _photo(context),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(title, style: Theme.of(context).textTheme.headlineSmall),
                  if (detail.isNotEmpty) Text(detail),
                  const SizedBox(height: 16),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.eco_outlined),
                      title: Text(price),
                      subtitle: Text(stock),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: onAction == null
                        ? null
                        : () => Navigator.pop(context, true),
                    child: Text(actionLabel),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (request == true && context.mounted) onAction?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _showDetails(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(aspectRatio: 1.45, child: _photo(context)),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (detail.isNotEmpty)
                  Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  price,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(stock, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
        if (showAction)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(onPressed: onAction, child: Text(actionLabel)),
          ),
      ],
    );
  }
}

class ProduceGrid extends StatelessWidget {
  const ProduceGrid({
    super.key,
    required this.count,
    required this.itemBuilder,
  });

  final int count;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final largeText = MediaQuery.textScalerOf(context).scale(14) > 19;
      final columns = constraints.maxWidth < 280 || largeText
          ? 1
          : constraints.maxWidth < 620
          ? 2
          : 3;
      const gap = 12.0;
      final cardWidth = (constraints.maxWidth - (columns - 1) * gap) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (var index = 0; index < count; index++)
            SizedBox(width: cardWidth, child: itemBuilder(context, index)),
        ],
      );
    },
  );
}
