import 'package:get/get.dart';
import 'package:souqna_anaqa/preferences/user_getstorage.dart';

class ApiSettings {
  static const baseUrl = "https://souqna.toldpath.com/api/v1/";
  static const storeSlug = "minima";
  static const storeUrl = "${baseUrl}stores/$storeSlug";

  /// أقصى انتظار لأي طلب: بعده يظهر «تعذر الاتصال بالخادم» بدل تحميل لا ينتهي.
  static const timeout = Duration(seconds: 20);

  static const store = storeUrl;
  static const home = "$storeUrl/home";
  static const products = "$storeUrl/products";
  static const categories = "$storeUrl/categories";
  static const login = "$storeUrl/auth/login";
  static const register = "$storeUrl/auth/register";
  static const logout = "$storeUrl/auth/logout";
  static const profile = "$storeUrl/auth/me";
  static const updateProfile = "$storeUrl/auth/profile";
  static const cart = "$storeUrl/cart";
  static const cartItems = "$storeUrl/cart/items";
  static const cartCoupon = "$storeUrl/cart/coupon";
  static const favorites = "$storeUrl/favorites";
  static const checkout = "$storeUrl/checkout";
  static const orders = "$storeUrl/orders";

  /// لغة الطلبات = لغة التطبيق الحالية، فتأتي ردود الخادم بنفس اللغة.
  /// (GetMaterialApp يضبط Get.locale دائمًا؛ الافتراضي للاختبارات فقط.)
  static String get language => Get.locale?.languageCode ?? 'en';

  /// الـ headers الموحدة لكل الطلبات.
  /// [json]: يضيف Content-Type للطلبات التي ترسل body.
  /// [auth]: يرسل التوكن إن وُجد (الطلبات العامة تمرر false).
  static Map<String, String> headers({bool json = false, bool auth = true}) {
    final token = auth ? UserGetStorage().getToken() : '';
    return {
      'Accept': 'application/json',
      if (json) 'Content-Type': 'application/json',
      'Accept-Language': language,
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }
}
