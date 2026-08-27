import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/product_provider.dart';
import '../widgets/custom_text_field.dart';
import 'barcode_scanner_screen.dart';

/// شاشة إضافة صنف جديد أو تعديل صنف موجود
class ProductFormScreen extends StatefulWidget {
  final Product? product;
  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameCtrl;
  late TextEditingController _barcodeCtrl;
  late TextEditingController _categoryCtrl;
  late TextEditingController _purchasePriceCtrl;
  late TextEditingController _salePriceCtrl;
  late TextEditingController _stockCtrl;
  late TextEditingController _minAlertCtrl;

  bool _isSaving = false;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _barcodeCtrl = TextEditingController(text: p?.barcode ?? '');
    _categoryCtrl = TextEditingController(text: p?.category ?? '');
    _purchasePriceCtrl =
        TextEditingController(text: p?.purchasePrice.toString() ?? '');
    _salePriceCtrl =
        TextEditingController(text: p?.salePrice.toString() ?? '');
    _stockCtrl =
        TextEditingController(text: p?.stockQuantity.toString() ?? '0');
    _minAlertCtrl =
        TextEditingController(text: p?.minAlertLimit.toString() ?? '0');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _barcodeCtrl.dispose();
    _categoryCtrl.dispose();
    _purchasePriceCtrl.dispose();
    _salePriceCtrl.dispose();
    _stockCtrl.dispose();
    _minAlertCtrl.dispose();
    super.dispose();
  }

  Future<void> _scanBarcode() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
    if (result != null) {
      setState(() => _barcodeCtrl.text = result);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final provider = context.read<ProductProvider>();
    final product = Product(
      id: widget.product?.id ?? '',
      name: _nameCtrl.text.trim(),
      barcode:
          _barcodeCtrl.text.trim().isEmpty ? null : _barcodeCtrl.text.trim(),
      category: _categoryCtrl.text.trim().isEmpty
          ? null
          : _categoryCtrl.text.trim(),
      purchasePrice: double.tryParse(_purchasePriceCtrl.text) ?? 0,
      salePrice: double.tryParse(_salePriceCtrl.text) ?? 0,
      stockQuantity: int.tryParse(_stockCtrl.text) ?? 0,
      minAlertLimit: int.tryParse(_minAlertCtrl.text) ?? 0,
    );

    final success = _isEditing
        ? await provider.updateProduct(product)
        : await provider.addProduct(product);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage ?? 'حدث خطأ غير متوقع')),
      );
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذا الصنف؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true && widget.product != null) {
      final ok = await context
          .read<ProductProvider>()
          .deleteProduct(widget.product!.id);
      if (ok && mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'تعديل الصنف' : 'إضافة صنف جديد'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CustomTextField(
              controller: _nameCtrl,
              label: 'اسم الصنف',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'الاسم مطلوب' : null,
            ),
            CustomTextField(
              controller: _barcodeCtrl,
              label: 'الباركود',
              suffixIcon: IconButton(
                icon: const Icon(Icons.qr_code_scanner),
                onPressed: _scanBarcode,
              ),
            ),
            CustomTextField(controller: _categoryCtrl, label: 'التصنيف'),
            CustomTextField(
              controller: _purchasePriceCtrl,
              label: 'سعر الشراء',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            CustomTextField(
              controller: _salePriceCtrl,
              label: 'سعر البيع',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            CustomTextField(
              controller: _stockCtrl,
              label: 'الكمية الحالية بالمخزن',
              keyboardType: TextInputType.number,
              validator: (v) => (v == null || int.tryParse(v) == null)
                  ? 'رقم غير صحيح'
                  : null,
            ),
            CustomTextField(
              controller: _minAlertCtrl,
              label: 'حد التنبيه الأدنى',
              keyboardType: TextInputType.number,
              validator: (v) => (v == null || int.tryParse(v) == null)
                  ? 'رقم غير صحيح'
                  : null,
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('حفظ'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
