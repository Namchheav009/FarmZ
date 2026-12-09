import 'package:flutter/material.dart';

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
  Widget build(BuildContext c) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.all(12),
      leading: const CircleAvatar(
        backgroundColor: Color(0xffe8f5e9),
        child: Icon(Icons.eco, color: Color(0xff237a45)),
      ),
      title: Text(
        product.title,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        '${product.farmer} • ${product.location}\n\$${product.price.toStringAsFixed(2)} / ${product.unit} • សល់ ${product.stock.toStringAsFixed(0)}',
      ),
      isThreeLine: true,
      trailing: FilledButton(
        onPressed: product.stock > 0 ? onRequest : null,
        child: const Text('ស្នើ'),
      ),
    ),
  );
}
