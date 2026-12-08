import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:souqna_anaqa/api/api_settings.dart';
import 'package:souqna_anaqa/models/product.dart';
import 'package:souqna_anaqa/models/product_details.dart';
import 'package:souqna_anaqa/models/review.dart';
import 'package:souqna_anaqa/utils/helpers.dart';
import 'package:souqna_anaqa/widget/loading.dart';

/// تفاصيل المنتج + منتجات مشابهة + التقييمات.
class ProductDetailsGetxController extends GetxController {
  var isLoading = false.obs;
  var product = Rxn<Product>();
  var relatedList = <Product>[].obs;
  var reviewsSummary = Rxn<ReviewsSummary>();
  final RxString errorMessage = ''.obs;

  Future<void> fetchProductDetails({required int id}) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final response = await http
          .get(
        Uri.parse('${ApiSettings.products}/$id'),
        headers: ApiSettings.headers(),
      )
          .timeout(ApiSettings.timeout);

      final body = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && body['success'] == true) {
        final model = ProductDetailsResponse.fromJson(body);
        product.value = model.product;
        relatedList.value = model.related ?? [];
        reviewsSummary.value = model.reviewsSummary;
      } else {
        errorMessage.value = body['message'] ?? 'product_load_failed'.tr;
      }
    } catch (e) {
      errorMessage.value = 'network_error'.tr;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addReview({
    required int productId,
    required int rating,
    String? comment,
  }) async {
    LoadingOverlay.showCustomLoading();

    try {
      final response = await http
          .post(
        Uri.parse('${ApiSettings.products}/$productId/reviews'),
        headers: ApiSettings.headers(json: true),
        body: jsonEncode({
          'rating': rating,
          'comment': comment?.trim() ?? '',
        }),
      )
          .timeout(ApiSettings.timeout);

      final body = jsonDecode(utf8.decode(response.bodyBytes));

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          body['success'] == true) {
        Helpers.showSnackBar(message: body['message'] ?? 'review_thanks'.tr);
        return true;
      } else {
        Helpers.showSnackBar(
          message: body['message'] ?? 'review_failed'.tr,
          error: true,
        );
        return false;
      }
    } catch (e) {
      Helpers.showSnackBar(
        message: 'network_error'.tr,
        error: true,
      );
      return false;
    } finally {
      LoadingOverlay.hideCustomLoading();
    }
  }
}