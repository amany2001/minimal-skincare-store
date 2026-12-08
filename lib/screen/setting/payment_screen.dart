import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:souqna_anaqa/utils/responsive.dart';

import 'package:souqna_anaqa/getx_controller/app_getx_controller.dart';
import 'package:souqna_anaqa/getx_controller/user_profile_getx_controller.dart';
import 'package:souqna_anaqa/getx_controller/cart_getx_controller.dart';
import 'package:souqna_anaqa/getx_controller/order_getx_controller.dart';
import 'package:souqna_anaqa/utils/helpers.dart';
import 'package:souqna_anaqa/screen/setting/order_success_screen.dart';
import 'package:souqna_anaqa/utils/app_colors.dart';

/// Checkout: delivery details, payment method, and final summary.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<PaymentScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(
    text: Get.find<UserProfileGetxController>().userProfile.value?.name,
  );
  final _phone = TextEditingController(
    text: Get.find<UserProfileGetxController>().userProfile.value?.phone,
  );
  final _address = TextEditingController();
  final _notes = TextEditingController();
  String _payment = 'cash';
  // After the first failed submit, re-validate as the user types so errors clear.
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  @override
  void dispose() {
    for (final c in [_name, _phone, _address, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }
    final OrderGetxController orderController = Get.find();
    final order = await orderController.checkout(
      name: _name.text,
      phone: _phone.text,
      address: _address.text,
      notes: _notes.text,
      payment: _payment,
    );
    if (order != null) {
      Get.off(
            () => OrderSuccessScreen(order: order),
        transition: Transition.zoom,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Get.find<CartGetxController>().summary.value;
    final store = Get.find<AppGetxController>().store.value;
    return Scaffold(
      appBar: AppBar(title: Text('checkout'.tr)),
      body: Form(
        key: _form,
        autovalidateMode: _autovalidate,
        child: ListView(
          padding: centeredPadding(
            MediaQuery.sizeOf(context).width,
            maxWidth: Responsive.readingMaxWidth,
            top: 8,
            bottom: 140 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            _StepTitle(number: 1, title: 'delivery_details'.tr),
            TextFormField(
              controller: _name,
              decoration: InputDecoration(
                labelText: 'recipient_name'.tr,
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
              validator: (v) =>
              (v ?? '').trim().length < 2 ? 'enter_recipient_name'.tr : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'phone_number'.tr,
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
              validator: (v) =>
              (v ?? '').trim().length < 7 ? 'enter_valid_phone'.tr : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _address,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'full_address'.tr,
                hintText: 'address_hint'.tr,
                prefixIcon: const Icon(Icons.location_on_outlined),
              ),
              validator: (v) =>
              (v ?? '').trim().length < 5 ? 'enter_full_address'.tr : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notes,
              decoration: InputDecoration(
                labelText: 'delivery_notes_optional'.tr,
                prefixIcon: Icon(Icons.sticky_note_2_outlined),
              ),
            ),
            _StepTitle(number: 2, title: 'payment_method'.tr),
            _PaymentOption(
              value: 'cash',
              group: _payment,
              icon: Icons.payments_outlined,
              title: 'cash_on_delivery'.tr,
              subtitle: 'cash_on_delivery_sub'.tr,
              onChanged: (v) => setState(() => _payment = v),
            ),
            const SizedBox(height: 12),
            _PaymentOption(
              value: 'card_demo',
              group: _payment,
              icon: Icons.credit_card_rounded,
              title: 'card_demo'.tr,
              subtitle: 'card_demo_sub'.tr,
              onChanged: (v) => setState(() => _payment = v),
            ),
            _StepTitle(number: 3, title: 'order_summary'.tr),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: AppShadows.soft,
              ),
              child: Column(
                children: [
                  ...s.items.map(
                        (i) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text(
                            '${i.quantity}×',
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              i.name,
                              textDirection: Fmt.dirOf(i.name),
                              textAlign: Fmt.alignOf(i.name),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            Fmt.money(i.lineTotal),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 22),
                  _Line('subtotal'.tr, Fmt.money(s.subtotal)),
                  if (s.discount > 0)
                    _Line(
                      'discount_with_code'.trParams({'code': s.couponCode ?? ''}),
                      Fmt.minus(s.discount),
                      color: AppColors.success,
                    ),
                  _Line(
                    'delivery'.tr,
                    s.deliveryFee == 0 ? 'free'.tr : Fmt.money(s.deliveryFee),
                  ),
                  const Divider(height: 22),
                  _Line('total'.tr, Fmt.money(s.total), bold: true),
                ],
              ),
            ),
            if (store?.address != null) ...[
              const SizedBox(height: 12),
              Text(
                'ships_from'.trParams({'address': '${store!.address}'}),
                style: TextStyle(color: AppColors.muted, fontSize: 12.5.sp),
              ),
            ],
          ],
        ),
      ),
      bottomSheet: Container(
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          14 + MediaQuery.paddingOf(context).bottom,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x0D2B2B2B),
              blurRadius: 20,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: MaxWidthBox(
          maxWidth: Responsive.readingMaxWidth,
          child: FilledButton(
            onPressed: _submit,
            child: Text(
              'place_order'.trParams({'amount': Fmt.money(s.total)}),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class _StepTitle extends StatelessWidget {
  const _StepTitle({required this.number, required this.title});

  final int number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: AppColors.primary,
            child: Text(
              '$number',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.value,
    required this.group,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onChanged,
  });

  final String value;
  final String group;
  final IconData icon;
  final String title;
  final String subtitle;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final active = value == group;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: active ? AppColors.primarySoft : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.line,
            width: active ? 1.2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: active ? AppColors.primary : AppColors.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(color: AppColors.muted, fontSize: 12.sp),
                  ),
                ],
              ),
            ),
            Icon(
              active
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: active ? AppColors.primary : AppColors.subtle,
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.color, this.bold = false});

  final String label;
  final String value;
  final Color? color;
  final bool bold;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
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
}