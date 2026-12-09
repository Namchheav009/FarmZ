import 'package:flutter/material.dart';

import '../../core/demo/demo_store.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/common_widgets.dart';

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
    final products = widget.store.search(query);
    return AnimatedBuilder(
      animation: widget.store,
      builder: (_, child) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Greet(name: 'អ្នកទិញ'),
          const SizedBox(height: 18),
          TextField(
            onChanged: (v) => setState(() => query = v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'ស្វែងរកផលិតផល...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 20),
          TitleRow(text: 'ផលិតផល ${products.length} មុខ'),
          const SizedBox(height: 12),
          ...products.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ProductCard(
                product: p,
                onRequest: () => _request(context, p),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _request(BuildContext context, DemoProduct product) {
    final controller = TextEditingController(text: '10');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('ស្នើ ${product.title}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: 'បរិមាណ (${product.unit})'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('បោះបង់'),
          ),
          FilledButton(
            onPressed: () {
              final order = widget.store.request(
                product,
                double.tryParse(controller.text) ?? 0,
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    order == null
                        ? 'បរិមាណមិនត្រឹមត្រូវ'
                        : 'បានបង្កើតសំណើ ${order.id}',
                  ),
                ),
              );
            },
            child: const Text('បញ្ជាក់'),
          ),
        ],
      ),
    );
  }
}
