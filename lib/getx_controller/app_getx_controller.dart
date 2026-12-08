import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:souqna_anaqa/api/api_settings.dart';
import 'package:souqna_anaqa/models/store_info.dart';
import 'package:souqna_anaqa/utils/app_colors.dart';
import 'package:souqna_anaqa/utils/helpers.dart';

/// معلومات المتجر (الاسم، الشعار، اللون، التوصيل) — تُحمّل مرة عند فتح التطبيق.
class AppGetxController extends GetxController {
  var isLoading = false.obs;
  var store = Rxn<StoreInfo>();
  var primary = AppColors.primary.obs;
  final RxString errorMessage = ''.obs;

  Future<bool> fetchStore() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await http
          .get(
        Uri.parse(ApiSettings.store),
        headers: ApiSettings.headers(auth: false),
      )
          .timeout(ApiSettings.timeout);

      final body = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && body['success'] == true) {
        final info = StoreInfoResponse.fromJson(body).data!;
        store.value = info;
        Fmt.symbol = info.currencySymbol;
        return true;
      } else {
        errorMessage.value = body['message'] ?? 'store_load_failed'.tr;
        return false;
      }
    } catch (e) {
      errorMessage.value = 'network_error'.tr;
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}