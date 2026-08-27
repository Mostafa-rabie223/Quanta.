import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/transaction_model.dart';
import 'supabase_service.dart';

/// يُرمى عندما تكون الكمية المطلوبة صرفها أكبر من الرصيد المتاح في المخزن
class InsufficientStockException implements Exception {
  final String message;
  InsufficientStockException(this.message);

  @override
  String toString() => message;
}

/// طبقة الوصول لبيانات الحركات (جدول transactions)
class TransactionService {
  final _client = SupabaseService.client;

  /// تسجيل حركة صادر/وارد.
  ///
  /// يتم التنفيذ بالكامل عبر دالة RPC واحدة (create_transaction) داخل
  /// قاعدة البيانات، بحيث تكون عملية "التحقق من الرصيد + تحديثه + تسجيل
  /// الحركة" ذرّية بالكامل (transaction واحدة مع قفل صف). هذا يمنع نهائياً
  /// إمكانية صرف كمية أكبر من المتاح، حتى مع طلبات متزامنة من عدة أجهزة.
  Future<TransactionModel> createTransaction({
    required String productId,
    required TransactionType type,
    required int quantity,
    String? note,
  }) async {
    try {
      final data = await _client.rpc('create_transaction', params: {
        'p_product_id': productId,
        'p_type': type.value,
        'p_quantity': quantity,
        'p_note': note,
      });
      return TransactionModel.fromJson(data as Map<String, dynamic>);
    } on PostgrestException catch (e) {
      if (e.message.contains('أكبر من الرصيد المتاح')) {
        throw InsufficientStockException(
          'لا يمكن تنفيذ العملية: الكمية المطلوبة أكبر من الرصيد المتاح في المخزن.',
        );
      }
      rethrow;
    }
  }

  /// جلب أحدث الحركات مع اسم المنتج المرتبط بها
  Future<List<TransactionModel>> fetchRecent({int limit = 100}) async {
    final data = await _client
        .from('transactions')
        .select('*, products(name)')
        .order('created_at', ascending: false)
        .limit(limit);
    return (data as List)
        .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// جلب حركات صنف معين (سجل حركة المخزون لصنف واحد)
  Future<List<TransactionModel>> fetchByProduct(String productId) async {
    final data = await _client
        .from('transactions')
        .select('*, products(name)')
        .eq('product_id', productId)
        .order('created_at', ascending: false);
    return (data as List)
        .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
