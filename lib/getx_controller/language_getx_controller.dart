import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:souqna_anaqa/getx_controller/app_getx_controller.dart';
import 'package:souqna_anaqa/getx_controller/cart_getx_controller.dart';
import 'package:souqna_anaqa/getx_controller/favorites_getx_controller.dart';
import 'package:souqna_anaqa/getx_controller/home_getx_controller.dart';
import 'package:souqna_anaqa/preferences/user_getstorage.dart';

/// لغة التطبيق: تُحفظ محليًا، وتُرسل للخادم في Accept-Language
/// حتى تأتي أسماء المنتجات والرسائل وحالات الطلب بنفس اللغة.
class LanguageGetxController extends GetxController {
  static const defaultCode = 'en';

  /// (الرمز، الاسم بلغته) — يظهر الاسم كما هو في كل اللغات.
  static const languages = [('en', 'English'), ('ar', 'العربية')];

  static List<Locale> get supportedLocales =>
      languages.map((l) => Locale(l.$1)).toList();

  final current = UserGetStorage().getLanguage().obs;

  Locale get locale => Locale(current.value);
  bool get isArabic => current.value == 'ar';

  String get currentName =>
      languages.firstWhere((l) => l.$1 == current.value).$2;

  Future<void> changeLanguage(String code) async {
    if (code == current.value) return;
    current.value = code;
    await UserGetStorage().saveLanguage(code);
    await Get.updateLocale(Locale(code));

    // محتوى الخادم (الأسماء، الأقسام، رسائل السلة) يُعاد جلبه باللغة الجديدة.
    Get.find<AppGetxController>().fetchStore();
    Get.find<HomeGetxController>().fetchHome();
    Get.find<CartGetxController>().fetchCart();
    Get.find<FavoritesGetxController>().fetchFavorites();
  }
}
