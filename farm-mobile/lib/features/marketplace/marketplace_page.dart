import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../core/demo/demo_store.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/common_widgets.dart';
import 'order_quantity_dialog.dart';

class MarketplacePage extends StatefulWidget {
  const MarketplacePage({super.key, required this.store});
  final DemoStore store;
  @override
  State<MarketplacePage> createState() => _MarketplacePageState();
}

class _MarketplacePageState extends State<MarketplacePage> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, child) {
        final products = widget.store.search(
          query.trim(),
          display: context.demoText,
        );
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              context.tr('What’s fresh this week'),
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            TextField(
              onChanged: (v) => setState(() => query = v),
              decoration: InputDecoration(
                prefixIcon: const Icon(CupertinoIcons.search),
                hintText: context.tr('Search products...'),
              ),
            ),
            const SizedBox(height: 20),
            TitleRow(
              text: context.tr('Products: {count}', {'count': products.length}),
            ),
            const SizedBox(height: 12),
            if (products.isEmpty) Text(context.tr('No listings found.')),
            ProduceGrid(
              count: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return ProductCard(
                  product: product,
                  onRequest: () => _request(context, product),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _request(BuildContext context, DemoProduct product) async {
    final quantity = await showOrderQuantityDialog(
      context,
      context.demoText(product.title),
      context.demoText(product.unit),
      product.stock,
    );
    if (quantity == null || !context.mounted) return;
    final order = widget.store.request(product, quantity);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          order == null
              ? context.tr('Invalid quantity')
              : context.tr('Request {id} created', {'id': order.id}),
        ),
      ),
    );
  }
}
