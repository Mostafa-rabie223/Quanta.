import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../models/transaction_model.dart';
import '../providers/product_provider.dart';
import '../providers/transaction_provider.dart';
import '../widgets/transaction_tile.dart';
import 'barcode_scanner_screen.dart';

/// شاشة أذونات الصادر والوارد: عرض سجل الحركات + تسجيل حركة جديدة
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionProvider>().loadRecent();
      context.read<ProductProvider>().loadProducts();
    });
  }

  void _openNewTransactionSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _NewTransactionSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('أذونات الصادر والوارد')),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.transactions.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.transactions.isEmpty) {
            return const Center(child: Text('لا توجد حركات مسجلة بعد'));
          }
          return RefreshIndicator(
            onRefresh: provider.loadRecent,
            child: ListView.builder(
              itemCount: provider.transactions.length,
              itemBuilder: (context, index) =>
                  TransactionTile(transaction: provider.transactions[index]),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewTransactionSheet,
        icon: const Icon(Icons.swap_vert),
        label: const Text('حركة جديدة'),
      ),
    );
  }
}

class _NewTransactionSheet extends StatefulWidget {
  const _NewTransactionSheet();

  @override
  State<_NewTransactionSheet> createState() => _NewTransactionSheetState();
}

class _NewTransactionSheetState extends State<_NewTransactionSheet> {
  Product? _selectedProduct;
  TransactionType _type = TransactionType.inType;
  final _quantityCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _quantityCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _scanForProduct() async {
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
    if (code == null || !mounted) return;
    final product = await context.read<ProductProvider>().findByBarcode(code);
    if (product != null) {
      setState(() {
        _selectedProduct = product;
        _error = null;
      });
    } else {
      setState(() => _error = 'لم يتم العثور على منتج بهذا الباركود');
    }
  }

  Future<void> _submit() async {
    setState(() => _error = null);

    if (_selectedProduct == null) {
      setState(() => _error = 'الرجاء اختيار الصنف أولاً');
      return;
    }
    final quantity = int.tryParse(_quantityCtrl.text);
    if (quantity == null || quantity <= 0) {
      setState(() => _error = 'الرجاء إدخال كمية صحيحة أكبر من صفر');
      return;
    }

    // فحص مبدئي وسريع في الواجهة لتحسين تجربة المستخدم فوراً.
    // الفحص الحاسم والملزم يتم دائماً داخل قاعدة البيانات (RPC) لمنع
    // أي تلاعب أو تجاوز حتى في حال تعديل بيانات الواجهة.
    if (_type == TransactionType.outType &&
        quantity > _selectedProduct!.stockQuantity) {
      setState(() => _error =
          'الكمية المطلوبة ($quantity) أكبر من الرصيد المتاح (${_selectedProduct!.stockQuantity})');
      return;
    }

    setState(() => _isSaving = true);
    final errorMessage =
        await context.read<TransactionProvider>().recordTransaction(
              productId: _selectedProduct!.id,
              type: _type,
              quantity: quantity,
              note:
                  _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
            );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (errorMessage != null) {
      setState(() => _error = errorMessage);
      return;
    }

    final newStock = _type == TransactionType.inType
        ? _selectedProduct!.stockQuantity + quantity
        : _selectedProduct!.stockQuantity - quantity;
    context
        .read<ProductProvider>()
        .applyLocalStockChange(_selectedProduct!.id, newStock);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>().products;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('تسجيل حركة جديدة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            DropdownButtonFormField<Product>(
              value: _selectedProduct,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'الصنف',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: _scanForProduct,
                ),
              ),
              items: products
                  .map((p) => DropdownMenuItem(
                        value: p,
                        child: Text('${p.name} (المتاح: ${p.stockQuantity})',
                            overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              onChanged: (p) => setState(() => _selectedProduct = p),
            ),
            const SizedBox(height: 12),
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(
                  value: TransactionType.inType,
                  label: Text('وارد (دخول)'),
                  icon: Icon(Icons.arrow_downward),
                ),
                ButtonSegment(
                  value: TransactionType.outType,
                  label: Text('صادر (خروج)'),
                  icon: Icon(Icons.arrow_upward),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _quantityCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'الكمية',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteCtrl,
              decoration: InputDecoration(
                labelText: 'ملاحظة (اختياري)',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 20),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('تأكيد الحركة'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
