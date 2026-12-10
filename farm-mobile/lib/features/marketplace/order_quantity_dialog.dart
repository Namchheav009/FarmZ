import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';

Future<double?> showOrderQuantityDialog(
  BuildContext context,
  String name,
  String unit,
  double stock,
) => showDialog<double>(
  context: context,
  builder: (_) => _OrderQuantityDialog(name: name, unit: unit, stock: stock),
);

class _OrderQuantityDialog extends StatelessWidget {
  _OrderQuantityDialog({
    required this.name,
    required this.unit,
    required this.stock,
  });

  final String name;
  final String unit;
  final double stock;
  final _form = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    var quantity = math.min(1.0, stock);
    return AlertDialog(
      title: Text(context.tr('Request {name}', {'name': name})),
      content: Form(
        key: _form,
        child: TextFormField(
          initialValue: quantity.toString(),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: context.tr('Quantity ({unit})', {'unit': unit}),
            helperText: context.tr('Stock: {quantity}', {'quantity': stock}),
          ),
          validator: (value) {
            final entered = double.tryParse(value?.trim() ?? '');
            if (entered == null ||
                !entered.isFinite ||
                entered <= 0 ||
                entered > stock) {
              return context.tr('Invalid quantity');
            }
            return null;
          },
          onSaved: (value) => quantity = double.parse(value!.trim()),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.tr('Cancel')),
        ),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            _form.currentState!.save();
            Navigator.pop(context, quantity);
          },
          child: Text(context.tr('Submit')),
        ),
      ],
    );
  }
}
