import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../widgets/stat_card.dart';
import '../widgets/low_stock_tile.dart';

/// شاشة لوحة التحكم: إحصائيات سريعة + تنبيهات نفاد المخزون
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لوحة التحكم - Quanta')),
      body: Consumer<ProductProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.products.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          final totalQuantity = provider.products
              .fold<int>(0, (sum, p) => sum + p.stockQuantity);

          return RefreshIndicator(
            onRefresh: provider.loadProducts,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.35,
                  children: [
                    StatCard(
                      title: 'إجمالي الأصناف',
                      value: '${provider.totalProducts}',
                      icon: Icons.inventory_2,
                      color: Colors.teal,
                    ),
                    StatCard(
                      title: 'أصناف قاربت على النفاد',
                      value: '${provider.lowStockProducts.length}',
                      icon: Icons.warning_amber_rounded,
                      color: Colors.orange,
                    ),
                    StatCard(
                      title: 'قيمة المخزون (بسعر الشراء)',
                      value: provider.totalStockValue.toStringAsFixed(2),
                      icon: Icons.attach_money,
                      color: Colors.indigo,
                    ),
                    StatCard(
                      title: 'إجمالي الكمية بالمخزن',
                      value: '$totalQuantity',
                      icon: Icons.warehouse,
                      color: Colors.blueGrey,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'تنبيهات نفاد المخزون',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (provider.lowStockProducts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text('لا توجد أصناف قاربت على النفاد حالياً 👍'),
                  )
                else
                  Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      children: provider.lowStockProducts
                          .map((p) => LowStockTile(product: p))
                          .toList(),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
