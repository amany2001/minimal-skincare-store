import 'package:get/get.dart';

import 'package:souqna_anaqa/translations/ar.dart';
import 'package:souqna_anaqa/translations/en.dart';

/// ملف الترجمة الذي يقرأه GetMaterialApp.
/// لإضافة نص جديد: أضف المفتاح في en.dart و ar.dart ثم استخدم 'key'.tr
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {'en': en, 'ar': ar};
}
