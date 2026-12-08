import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:souqna_anaqa/api/api_settings.dart';
import 'package:souqna_anaqa/models/banner_item.dart';
import 'package:souqna_anaqa/models/category.dart';
import 'package:souqna_anaqa/models/home.dart';
import 'package:souqna_anaqa/models/product.dart';

/// الشاشة الرئيسية تأتي في طلب واحد: /home
class HomeGetxController extends GetxController {
  var isLoading = true.obs;
  var banners = <BannerItem>[].obs;
  var categories = <Category>[].obs;
  var featured = <Product>[].obs;
  var newest = <Product>[].obs;
  var bestSellers = <Product>[].obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    fetchHome();
    super.onInit();
  }

  Future<void> fetchHome() async {
    if (featured.isEmpty) isLoading.value = true;
    errorMessage.value = '';
    try {
      final response = await http
          .get(
        Uri.parse(ApiSettings.home),
        headers: ApiSettings.headers(),
      )
          .timeout(ApiSettings.timeout);

      final body = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && body['success'] == true) {
        final homeData = HomeResponse.fromJson(body);
        banners.value = homeData.banners!;
        categories.value = homeData.categories ?? [];
        featured.value = homeData.featured ?? [];
        newest.value = homeData.newest ?? [];
        bestSellers.value = homeData.bestSellers ?? [];
      } else {
        errorMessage.value = body['message'] ?? 'home_load_failed'.tr;
      }
    } catch (e) {
      errorMessage.value = 'network_error'.tr;
    } finally {
      isLoading.value = false;
    }
  }
}