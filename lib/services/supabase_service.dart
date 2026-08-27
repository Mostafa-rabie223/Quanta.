import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/supabase_config.dart';

/// نقطة وصول موحدة لعميل Supabase تُستخدم من كل الخدمات في التطبيق
class SupabaseService {
  SupabaseService._();
  static SupabaseClient get client => SupabaseConfig.client;
}
