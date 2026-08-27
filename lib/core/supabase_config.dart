import 'package:supabase_flutter/supabase_flutter.dart';

/// إعدادات الاتصال بـ Supabase.
///
/// قم باستبدال القيمتين أدناه ببيانات مشروعك الخاص:
/// 1. ادخل إلى https://supabase.com وأنشئ مشروعاً جديداً (مجاني).
/// 2. من Project Settings -> API انسخ الـ "Project URL" و "anon public key".
/// 3. الصقهما هنا بدلاً من القيم التجريبية.
class SupabaseConfig {
  static const String supabaseUrl = 'https://xskktubbidnciuwppdtb.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_VOIV2eTqJPAjPai2TSfXoA_q5vs_M_Z';

  /// يُستدعى مرة واحدة في main() قبل تشغيل التطبيق
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  /// نقطة وصول سريعة لعميل Supabase من أي مكان في التطبيق
  static SupabaseClient get client => Supabase.instance.client;
}
