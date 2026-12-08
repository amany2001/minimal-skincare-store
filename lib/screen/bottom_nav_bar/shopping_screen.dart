import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:souqna_anaqa/getx_controller/user_profile_getx_controller.dart';
import 'package:souqna_anaqa/getx_controller/cart_getx_controller.dart';
import 'package:souqna_anaqa/utils/helpers.dart';
import 'package:souqna_anaqa/utils/app_colors.dart';
import 'package:souqna_anaqa/utils/responsive.dart';
import 'package:souqna_anaqa/models/cart.dart';
import 'package:souqna_anaqa/widget/net_image.dart';
import 'package:souqna_anaqa/widget/quantity_stepper.dart';
import 'package:souqna_anaqa/widget/states.dart';
import 'package:souqna_anaqa/screen/bottom_nav_bar/main_screen.dart';
import 'package:souqna_anaqa/screen/auth/login_screen.dart';
import 'package:souqna_anaqa/screen/home/product_details_screen.dart';
import 'package:souqna_anaqa/screen/setting/payment_screen.dart';

/// Cart: items, coupon, summary, and checkout.
class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CartGetxController cart = Get.find();
    return Scaffold(
      appBar: AppBar(
        title: Obx(
              () => Text(
                cart.count > 0
                    ? 'cart_title_count'.trParams({'count': '${cart.count}'})
                    : 'nav_cart'.tr,
              ),
        ),
      ),
      body: Obx(() {
        if (!Get.find<UserProfileGetxController>().isLoggedIn) {
          return EmptyView(
            icon: Icons.lock_outline_rounded,
            title: 'signin_view_cart'.tr,
            body: 'cart_signin_body'.tr,
            action: 'sign_in'.tr,
            onAction: () => Get.to(() => const LoginScreen()),
          );
        }
        if (cart.isLoading.value && cart.summary.value.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        final s = cart.summary.value;
        if (s.isEmpty) {
          return EmptyView(
            icon: Icons.shopping_bag_outlined,
            title: 'cart_empty'.tr,
            body: 'cart_empty_body'.tr,
            action: 'start_shopping'.tr,
            onAction: () => MainScreenController.to.go(0),
          );
        }
        return RefreshIndicator(
          onRefresh: cart.fetchCart,
          child: ListView(
            // Bottom space = floating bar + the checkout sheet above it.
            padding: centeredPadding(
              MediaQuery.sizeOf(context).width,
              maxWidth: Responsive.readingMaxWidth,
              top: 8,
              bottom: Responsive.bottomClearance(context, 150),
            ),
            children: [
              ...s.items.map((item) => _CartLine(item)),
              const SizedBox(height: 8),
              _CouponBox(s),
              const SizedBox(height: 16),
              _Summary(s),
            ],
          ),
        );
      }),
      bottomSheet: Obx(() {
        final s = cart.summary.value;
        // Hide the bar while typing a coupon, otherwise it rises with the
        // keyboard and covers the coupon field.
        if (!Get.find<UserProfileGetxController>().isLoggedIn ||
            s.isEmpty ||
            _couponFocused.value) {
          return const SizedBox.shrink();
        }
        return Container(
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            14 + MediaQuery.paddingOf(context).bottom,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
            boxShadow: [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 20,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: MaxWidthBox(
            maxWidth: Responsive.readingMaxWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!s.meetsMinOrder)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      'min_order_hint'.trParams({
                        'amount': Fmt.money(s.minOrder - s.subtotal),
                      }),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.danger,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                FilledButton(
                  onPressed: s.meetsMinOrder
                      ? () => Get.to(() => const PaymentScreen())
                      : null,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(child: Text('checkout'.tr)),
                      const SizedBox(width: 12),
                      Text(Fmt.money(s.total)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _CartLine extends StatelessWidget {
  const _CartLine(this.item);

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final CartGetxController cart = Get.find();
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) => cart.removeItem(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: AppShadows.soft,
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () =>
                  Get.to(() => ProductDetailsScreen(id: item.productId)),
              child: NetImage(
                item.image,
                width: 86.r,
                height: 100.r,
                radius: AppRadius.md.r,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    textDirection: Fmt.dirOf(item.name),
                    textAlign: Fmt.alignOf(item.name),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14.sp,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _OptionsRow(item.options),
                  if (!item.isAvailable)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'quantity_unavailable'.tr,
                        style: TextStyle(
                          color: AppColors.danger,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          Fmt.money(item.lineTotal),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15.sp,
                          ),
                        ),
                      ),
                      Obx(
                            () => QuantityStepper(
                          compact: true,
                          value: item.quantity,
                          max: item.stock,
                          busy: cart.busyItemId.value == item.id,
                          onChanged: (q) => cart.updateQuantity(item, q),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionsRow extends StatelessWidget {
  const _OptionsRow(this.options);

  final Map<String, String> options;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        if (options['size'] != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.sand,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(
              'size_value'.trParams({'value': options['size']!}),
              style: TextStyle(fontSize: 11.5.sp),
            ),
          ),
        if (options['color'] != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.sand,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${'color'.tr} ', style: TextStyle(fontSize: 11.5.sp)),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Fmt.hex(options['color']),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.line),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// True while the coupon field has focus (the keyboard is open for it).
final RxBool _couponFocused = false.obs;

class _CouponBox extends StatefulWidget {
  const _CouponBox(this.summary);

  final CartSummary summary;

  @override
  State<_CouponBox> createState() => _CouponBoxState();
}

class _CouponBoxState extends State<_CouponBox> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  final CartGetxController cart = Get.find();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => _couponFocused.value = _focus.hasFocus);
  }

  @override
  void dispose() {
    _couponFocused.value = false;
    _focus.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final ok = await cart.applyCoupon(_code.text);
    if (ok) {
      _code.clear();
      if (mounted) FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;
    if (s.couponCode != null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: (s.couponError == null ? AppColors.success : AppColors.danger)
              .withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color:
            (s.couponError == null ? AppColors.success : AppColors.danger)
                .withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.local_offer_rounded,
              color: s.couponError == null
                  ? AppColors.success
                  : AppColors.danger,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.couponCode!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    s.couponError ??
                        'you_saved'.trParams({'amount': Fmt.money(s.discount)}),
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      color: s.couponError == null
                          ? AppColors.success
                          : AppColors.danger,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: cart.removeCoupon,
              child: Text('remove'.tr),
            ),
          ],
        ),
      );
    }
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _code,
            focusNode: _focus,
            onTapOutside: (_) => _focus.unfocus(),
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: 'discount_code'.tr,
              prefixIcon: Icon(Icons.local_offer_outlined),
            ),
            onSubmitted: (_) => _apply(),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          height: 54,
          child: Obx(
                () => FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(96, 54),
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: cart.isSubmitting.value ? null : _apply,
              child: cart.isSubmitting.value
                  ? SizedBox(
                width: 18,
                height: 18,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : Text('apply'.tr),
            ),
          ),
        ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary(this.s);

  final CartSummary s;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, String value, {Color? color, bool bold = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: bold ? AppColors.ink : AppColors.muted,
                    fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
                    fontSize: (bold ? 16 : 14).sp,
                  ),
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: color ?? AppColors.ink,
                  fontWeight: bold ? FontWeight.w600 : FontWeight.w600,
                  fontSize: (bold ? 17 : 14).sp,
                ),
              ),
            ],
          ),
        );
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        children: [
          row(
            'subtotal_items'.trParams({'items': Fmt.plural('items', s.itemsCount)}),
            Fmt.money(s.subtotal),
          ),
          if (s.discount > 0)
            row(
              'discount'.tr,
              Fmt.minus(s.discount),
              color: AppColors.success,
            ),
          row(
            'delivery'.tr,
            s.deliveryFee == 0 ? 'free'.tr : Fmt.money(s.deliveryFee),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(),
          ),
          row('total'.tr, Fmt.money(s.total), bold: true),
        ],
      ),
    );
  }
}