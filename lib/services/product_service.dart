import '../models/product_model.dart';
import 'supabase_service.dart';

/// طبقة الوصول لبيانات المنتجات في Supabase (جدول products)
class ProductService {
  final _client = SupabaseService.client;
  static const _table = 'products';

  /// جلب كل المنتجات، مع إمكانية البحث بالاسم أو الباركود أو التصنيف
  Future<List<Product>> fetchAll({String? searchQuery}) async {
    final hasQuery = searchQuery != null && searchQuery.trim().isNotEmpty;

    final data = hasQuery
        ? await _client
            .from(_table)
            .select()
            .or('name.ilike.%$searchQuery%,barcode.ilike.%$searchQuery%,category.ilike.%$searchQuery%')
            .order('name', ascending: true)
        : await _client.from(_table).select().order('name', ascending: true);

    return (data as List)
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// البحث عن منتج بواسطة الباركود (تُستخدم بعد مسح الباركود بالكاميرا)
  Future<Product?> fetchByBarcode(String barcode) async {
    final data = await _client
        .from(_table)
        .select()
        .eq('barcode', barcode)
        .maybeSingle();
    if (data == null) return null;
    return Product.fromJson(data);
  }

  Future<Product> addProduct(Product product) async {
    final data = await _client
        .from(_table)
        .insert(product.toInsertJson())
        .select()
        .single();
    return Product.fromJson(data);
  }

  Future<Product> updateProduct(Product product) async {
    final data = await _client
        .from(_table)
        .update(product.toInsertJson())
        .eq('id', product.id)
        .select()
        .single();
    return Product.fromJson(data);
  }

  Future<void> deleteProduct(String id) async {
    await _client.from(_table).delete().eq('id', id);
  }
}
