/// نموذج بيانات المنتج (الصنف) في المخزن
class Product {
  final String id;
  final String name;
  final String? barcode;
  final String? category;
  final double purchasePrice;
  final double salePrice;
  final int stockQuantity;
  final int minAlertLimit;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Product({
    required this.id,
    required this.name,
    this.barcode,
    this.category,
    required this.purchasePrice,
    required this.salePrice,
    required this.stockQuantity,
    required this.minAlertLimit,
    this.createdAt,
    this.updatedAt,
  });

  /// هل الصنف وصل للحد الأدنى المسموح به (تنبيه نفاد)
  bool get isLowStock => stockQuantity <= minAlertLimit;

  /// القيمة الإجمالية للكمية المتبقية بسعر الشراء
  double get stockValue => purchasePrice * stockQuantity;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      barcode: json['barcode'] as String?,
      category: json['category'] as String?,
      purchasePrice: (json['purchase_price'] as num?)?.toDouble() ?? 0,
      salePrice: (json['sale_price'] as num?)?.toDouble() ?? 0,
      stockQuantity: (json['stock_quantity'] as num?)?.toInt() ?? 0,
      minAlertLimit: (json['min_alert_limit'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  /// يستخدم عند الإضافة أو التعديل (لا يرسل id / created_at / updated_at)
  Map<String, dynamic> toInsertJson() {
    return {
      'name': name,
      'barcode': barcode,
      'category': category,
      'purchase_price': purchasePrice,
      'sale_price': salePrice,
      'stock_quantity': stockQuantity,
      'min_alert_limit': minAlertLimit,
    };
  }

  Product copyWith({
    String? id,
    String? name,
    String? barcode,
    String? category,
    double? purchasePrice,
    double? salePrice,
    int? stockQuantity,
    int? minAlertLimit,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      barcode: barcode ?? this.barcode,
      category: category ?? this.category,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      salePrice: salePrice ?? this.salePrice,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      minAlertLimit: minAlertLimit ?? this.minAlertLimit,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
