# Quanta - تطبيق إدارة المخازن

تطبيق موبايل مجاني بالكامل لإدارة المخازن، مبني بـ **Flutter** و **Supabase** (PostgreSQL).

## 1. هيكل المشروع

```
quanta/
├── pubspec.yaml
├── supabase/
│   └── schema.sql              # سكربت إنشاء الجداول والدوال على Supabase
└── lib/
    ├── main.dart                # نقطة تشغيل التطبيق
    ├── core/
    │   └── supabase_config.dart # إعدادات الاتصال بـ Supabase
    ├── models/
    │   ├── product_model.dart
    │   └── transaction_model.dart
    ├── services/
    │   ├── supabase_service.dart
    │   ├── product_service.dart
    │   └── transaction_service.dart
    ├── providers/
    │   ├── product_provider.dart
    │   └── transaction_provider.dart
    ├── screens/
    │   ├── home_screen.dart
    │   ├── dashboard_screen.dart
    │   ├── products_screen.dart
    │   ├── product_form_screen.dart
    │   ├── transactions_screen.dart
    │   └── barcode_scanner_screen.dart
    └── widgets/
        ├── stat_card.dart
        ├── product_card.dart
        ├── low_stock_tile.dart
        ├── transaction_tile.dart
        └── custom_text_field.dart
```

## 2. إعداد قاعدة البيانات (Supabase - مجاني)

1. أنشئ حساباً على [supabase.com](https://supabase.com) ثم أنشئ مشروعاً جديداً (الخطة المجانية كافية تماماً).
2. من القائمة الجانبية اذهب إلى **SQL Editor**.
3. افتح ملف `supabase/schema.sql` من هذا المشروع، انسخ محتواه بالكامل، والصقه في المحرر، ثم اضغط **Run**.
   - هذا السكربت ينشئ جدولي `products` و `transactions`.
   - كما ينشئ دالة `create_transaction` التي تنفذ عملية "التحقق من الرصيد + تحديثه + تسجيل الحركة" **كعملية واحدة ذرّية** داخل قاعدة البيانات، بحيث يستحيل تماماً صرف كمية أكبر من المتاح، حتى مع استخدام التطبيق من عدة أجهزة في نفس اللحظة.
4. من **Project Settings -> API** انسخ:
   - `Project URL`
   - `anon public` key

## 3. ربط التطبيق بـ Supabase

افتح الملف `lib/core/supabase_config.dart` وضع القيم التي نسختها:

```dart
static const String supabaseUrl = 'https://YOUR_PROJECT_ID.supabase.co';
static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
```

## 4. تثبيت الحزم وتشغيل التطبيق

```bash
flutter pub get
flutter run
```

## 5. صلاحية الكاميرا (لقراءة الباركود)

أضف الصلاحيات التالية حتى تعمل ميزة مسح الباركود:

**Android** — في `android/app/src/main/AndroidManifest.xml` داخل وسم `<manifest>`:

```xml
<uses-permission android:name="android.permission.CAMERA" />
```

وفي `android/app/build.gradle` تأكد أن:

```gradle
minSdkVersion 21
```

**iOS** — في `ios/Runner/Info.plist` أضف:

```xml
<key>NSCameraUsageDescription</key>
<string>يحتاج التطبيق إلى الكاميرا لمسح الباركود</string>
```

## 6. ملاحظات أمنية مهمّة قبل النشر الفعلي

سكربت `schema.sql` يفعّل سياسات RLS مفتوحة بالكامل لتسهيل التجربة أثناء التطوير.
قبل نشر التطبيق لعملاء حقيقيين:

- فعّل **Supabase Auth** (بريد إلكتروني / OTP / إلخ) وأنشئ حسابات لموظفي المخزن.
- عدّل سياسات RLS في `products` و `transactions` بحيث تشترط تسجيل الدخول، مثلاً:
  ```sql
  create policy "authenticated only" on products
    for all using (auth.role() = 'authenticated');
  ```
- إذا احتجت صلاحيات مختلفة (مدير / أمين مخزن)، أضف جدول `profiles` مرتبط بـ `auth.users` وقيّد السياسات حسب الدور.

## 7. لماذا هذا التصميم يمنع تجاوز المخزون؟

منطق منع الصرف الزائد **لا يعتمد على واجهة Flutter فقط** (لأن ذلك قد يُتجاوز بسهولة)، بل يتم التحقق النهائي داخل دالة `create_transaction` في PostgreSQL نفسها، باستخدام `SELECT ... FOR UPDATE` لقفل صف المنتج طوال مدة المعاملة. هذا يضمن:

- استحالة تنفيذ عمليتي صرف متزامنتين تُفرغان المخزون تحت الصفر.
- ثبات النتيجة حتى مع فقدان الاتصال أو إعادة المحاولة.

واجهة Flutter تقوم بفحص أولي سريع فقط لتحسين تجربة المستخدم (رسالة فورية)، لكن القرار الحاسم دائماً من قاعدة البيانات.

## 8. الحزم المستخدمة (كلها مجانية ومفتوحة المصدر)

| الحزمة | الاستخدام |
|---|---|
| `supabase_flutter` | الاتصال بقاعدة البيانات والتخزين |
| `provider` | إدارة الحالة (State Management) |
| `mobile_scanner` | قراءة الباركود عبر الكاميرا |
| `intl` | تنسيق التواريخ |
| `uuid` | توليد معرفات فريدة عند الحاجة |
