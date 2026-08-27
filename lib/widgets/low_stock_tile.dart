import 'package:flutter/material.dart';
import '../models/product_model.dart';

/// عنصر يمثل صنفاً واحداً في قائمة تنبيهات نفاد المخزون
class LowStockTile extends StatelessWidget {
  final Product product;
  const LowStockTile({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.warning_amber_rounded, color: Colors.orange),
      title: Text(product.name),
      subtitle: Text('الحد الأدنى: ${product.minAlertLimit}'),
      trailing: Text(
        '${product.stockQuantity}',
        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
      ),
    );
  }
}
