/// نوع الحركة: وارد (دخول بضاعة) أو صادر (خروج بضاعة)
enum TransactionType { inType, outType }

extension TransactionTypeX on TransactionType {
  String get value => this == TransactionType.inType ? 'in' : 'out';

  String get label => this == TransactionType.inType ? 'وارد' : 'صادر';

  static TransactionType fromValue(String value) {
    return value == 'in' ? TransactionType.inType : TransactionType.outType;
  }
}

/// نموذج بيانات حركة صادر/وارد
class TransactionModel {
  final String id;
  final String productId;
  final TransactionType type;
  final int quantity;
  final String? note;
  final DateTime createdAt;

  /// يُملأ فقط عند الجلب مع بيانات المنتج (join) لعرض اسمه في القوائم
  final String? productName;

  TransactionModel({
    required this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    this.note,
    required this.createdAt,
    this.productName,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      type: TransactionTypeX.fromValue(json['type'] as String),
      quantity: (json['quantity'] as num).toInt(),
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      productName: (json['products'] is Map)
          ? (json['products']['name'] as String?)
          : null,
    );
  }
}
