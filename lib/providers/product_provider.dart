import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

/// يدير حالة قائمة المنتجات ويوفر عمليات CRUD لباقي الشاشات
class ProductProvider extends ChangeNotifier {
  final ProductService _service = ProductService();

  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// الأصناف التي وصلت أو تجاوزت حد التنبيه الأدنى
  List<Product> get lowStockProducts =>
      _products.where((p) => p.isLowStock).toList();

  int get totalProducts => _products.length;

  double get totalStockValue =>
      _products.fold(0, (sum, p) => sum + p.stockValue);

  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _products = await _service.fetchAll(searchQuery: _searchQuery);
    } catch (e) {
      _errorMessage = 'تعذر تحميل المنتجات: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> search(String query) async {
    _searchQuery = query;
    await loadProducts();
  }

  Future<Product?> findByBarcode(String barcode) async {
    try {
      return await _service.fetchByBarcode(barcode);
    } catch (_) {
      return null;
    }
  }

  Future<bool> addProduct(Product product) async {
    try {
      final created = await _service.addProduct(product);
      _products.insert(0, created);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'تعذر إضافة المنتج: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct(Product product) async {
    try {
      final updated = await _service.updateProduct(product);
      final index = _products.indexWhere((p) => p.id == product.id);
      if (index != -1) _products[index] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'تعذر تعديل المنتج: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(String id) async {
    try {
      await _service.deleteProduct(id);
      _products.removeWhere((p) => p.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'تعذر حذف المنتج: $e';
      notifyListeners();
      return false;
    }
  }

  /// تحديث الرصيد محلياً فوراً بعد إتمام حركة صادر/وارد، حتى تنعكس
  /// النتيجة في شاشتي المنتجات ولوحة التحكم دون انتظار إعادة تحميل كاملة
  void applyLocalStockChange(String productId, int newQuantity) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index != -1) {
      _products[index] =
          _products[index].copyWith(stockQuantity: newQuantity);
      notifyListeners();
    }
  }
}
