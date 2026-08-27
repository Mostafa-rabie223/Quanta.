import 'package:flutter/foundation.dart';
import '../models/transaction_model.dart';
import '../services/transaction_service.dart';

/// يدير حالة الحركات (الصادر والوارد) ويوفر تسجيل حركة جديدة
class TransactionProvider extends ChangeNotifier {
  final TransactionService _service = TransactionService();

  List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadRecent() async {
    _isLoading = true;
    notifyListeners();
    try {
      _transactions = await _service.fetchRecent();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'تعذر تحميل الحركات: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// ينفذ حركة صادر/وارد عبر الخدمة.
  /// يعيد null عند النجاح، أو نص رسالة الخطأ عند الفشل
  /// (مثل: محاولة صرف كمية أكبر من الرصيد المتاح).
  Future<String?> recordTransaction({
    required String productId,
    required TransactionType type,
    required int quantity,
    String? note,
  }) async {
    try {
      final tx = await _service.createTransaction(
        productId: productId,
        type: type,
        quantity: quantity,
        note: note,
      );
      _transactions.insert(0, tx);
      notifyListeners();
      return null;
    } on InsufficientStockException catch (e) {
      return e.message;
    } catch (e) {
      return 'حدث خطأ أثناء تنفيذ العملية: $e';
    }
  }
}
