import 'package:flutter/widgets.dart';
import 'package:shalyehati/app.dart';
import 'package:shalyehati/core/constants/app_constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  // 1. التأكد من ربط محرك فلاتر
  WidgetsFlutterBinding.ensureInitialized();

  // 2. تهيئة سوبابيس (يفضل استخدام await لضمان الانتهاء)
  try {
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
    );
    print("✅ Supabase initialized successfully");
  } catch (e) {
    print("❌ Error initializing Supabase: $e");
  }

  // 3. إذا كانت السيرفس الخاصة بك تقوم بمهام إضافية (مثل تهيئة جداول محلية)
  // أما إذا كانت تعيد عمل initialize فقط، فيمكنك الاستغناء عنها.
  // await SupabaseService().initialize();

  runApp(const App());
}
