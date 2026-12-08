import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:souqna_anaqa/api/api_settings.dart';
import 'package:souqna_anaqa/models/cart.dart';
import 'package:souqna_anaqa/preferences/user_getstorage.dart';
import 'package:souqna_anaqa/utils/helpers.dart';

/// السلة: كل عملية ترجع الملخص الكامل من الخادم (المجموع، الخصم، التوصيل، الإجمالي).
class CartGetxController extends GetxController {
  var isLoading = false.obs;
  var isSubmitting = false.obs;
  var summary = CartSummary().obs;
  var busyItemId = 0.obs;
  final RxString errorMessage = ''.obs;

  int get count => summary.value.itemsCount;

  @override
  void onInit() {
    fetchCart();
    super.onInit();
  }

  Future<void> fetchCart() async {
    String token = UserGetStorage().getToken();
    if (token.isEmpty) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await http
          .get(
        Uri.parse(ApiSettings.cart),
        headers: ApiSettings.headers(),
      )
          .timeout(ApiSettings.timeout);

      final body = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && body['success'] == true) {
        summary.value = CartResponse.fromJson(body).data ?? CartSummary();
      } else {
        errorMessage.value = body['message'] ?? 'cart_load_failed'.tr;
      }
    } catch (e) {
      errorMessage.value = 'network_error'.tr;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addToCart({
    required int productId,
    int quantity = 1,
    Map<String, String>? options,
  }) async {
    isSubmitting.value = true;

    try {
      final response = await http
          .post(
        Uri.parse(ApiSettings.cartItems),
        headers: ApiSettings.headers(json: true),
        body: jsonEncode({
          'product_id': productId,
          'quantity': quantity,
          if (options != null && options.isNotEmpty) 'options': options,
        }),
      )
          .timeout(ApiSettings.timeout);

      final body = jsonDecode(utf8.decode(response.bodyBytes));

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          body['success'] == true) {
        summary.value = CartResponse.fromJson(body).data ?? CartSummary();
        Helpers.showSnackBar(message: body['message'] ?? 'added_to_cart'.tr);
        return true;
      } else {
        Helpers.showSnackBar(
          message: body['message'] ?? 'add_to_cart_failed'.tr,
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
      isSubmitting.value = false;
    }
  }

  Future<void> updateQuantity(CartItem item, int quantity) async {
    if (quantity < 1) return removeItem(item);
    busyItemId.value = item.id;

    try {
      final response = await http
          .patch(
        Uri.parse('${ApiSettings.cartItems}/${item.id}'),
        headers: ApiSettings.headers(json: true),
        body: jsonEncode({'quantity': quantity}),
      )
          .timeout(ApiSettings.timeout);

      final body = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && body['success'] == true) {
        summary.value = CartResponse.fromJson(body).data ?? CartSummary();
      } else {
        Helpers.showSnackBar(
          message: body['message'] ?? 'update_qty_failed'.tr,
          error: true,
        );
      }
    } catch (e) {
      Helpers.showSnackBar(
        message: 'network_error'.tr,
        error: true,
      );
    } finally {
      busyItemId.value = 0;
    }
  }

  Future<void> removeItem(CartItem item) async {
    busyItemId.value = item.id;

    try {
      final response = await http
          .delete(
        Uri.parse('${ApiSettings.cartItems}/${item.id}'),
        headers: ApiSettings.headers(),
      )
          .timeout(ApiSettings.timeout);

      final body = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && body['success'] == true) {
        summary.value = CartResponse.fromJson(body).data ?? CartSummary();
      } else {
        Helpers.showSnackBar(
          message: body['message'] ?? 'remove_item_failed'.tr,
          error: true,
        );
        fetchCart();
      }
    } catch (e) {
      Helpers.showSnackBar(
        message: 'network_error'.tr,
        error: true,
      );
      fetchCart();
    } finally {
      busyItemId.value = 0;
    }
  }

  Future<bool> applyCoupon(String code) async {
    if (code.trim().isEmpty) return false;
    isSubmitting.value = true;

    try {
      final response = await http
          .post(
        Uri.parse(ApiSettings.cartCoupon),
        headers: ApiSettings.headers(json: true),
        body: jsonEncode({'code': code.trim()}),
      )
          .timeout(ApiSettings.timeout);

      final body = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && body['success'] == true) {
        summary.value = CartResponse.fromJson(body).data ?? CartSummary();
        Helpers.showSnackBar(message: body['message'] ?? 'coupon_applied'.tr);
        return true;
      } else {
        Helpers.showSnackBar(
          message: body['message'] ?? 'invalid_coupon'.tr,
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
      isSubmitting.value = false;
    }
  }

  Future<void> removeCoupon() async {
    try {
      final response = await http
          .delete(
        Uri.parse(ApiSettings.cartCoupon),
        headers: ApiSettings.headers(),
      )
          .timeout(ApiSettings.timeout);

      final body = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && body['success'] == true) {
        summary.value = CartResponse.fromJson(body).data ?? CartSummary();
      } else {
        Helpers.showSnackBar(
          message: body['message'] ?? 'remove_coupon_failed'.tr,
          error: true,
        );
      }
    } catch (e) {
      Helpers.showSnackBar(
        message: 'network_error'.tr,
        error: true,
      );
    }
  }

  void reset() => summary.value = CartSummary();
}