import 'package:flutter/material.dart';
import '../models/product_model.dart';

/// بطاقة تمثل منتجاً واحداً داخل قائمة المنتجات
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final lowStock = product.isLowStock;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor:
              lowStock ? Colors.red.shade50 : Colors.teal.shade50,
          child: Icon(
            Icons.inventory_2_outlined,
            color: lowStock ? Colors.red : Colors.teal,
          ),
        ),
        title: Text(product.name,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          '${product.category ?? "بدون تصنيف"} • باركود: ${product.barcode ?? "-"}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${product.stockQuantity}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: lowStock ? Colors.red : Colors.black87,
              ),
            ),
            const Text('الكمية',
                style: TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
