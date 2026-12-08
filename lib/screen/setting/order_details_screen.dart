import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:souqna_anaqa/utils/responsive.dart';

import 'package:souqna_anaqa/getx_controller/order_getx_controller.dart';
import 'package:souqna_anaqa/utils/helpers.dart';
import 'package:souqna_anaqa/utils/app_colors.dart';
import 'package:souqna_anaqa/models/order.dart';
import 'package:souqna_anaqa/widget/net_image.dart';
import 'package:souqna_anaqa/widget/states.dart';
import 'package:souqna_anaqa/screen/setting/order_screen.dart';
import 'package:souqna_anaqa/screen/home/product_details_screen.dart';

/// Order details with a progress timeline.
class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key, required this.id});

  final int id;

  @override
  State<OrderDetailsScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderDetailsScreen> {
  final OrderGetxController _orderController = Get.find();

  @override
  void initState() {
    super.initState();
    _orderController.fetchOrderDetails(id: widget.id);
  }

  Future<void> _load() => _orderController.fetchOrderDetails(id: widget.id);

  Future<void> _cancel() async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('cancel_order'.tr),
        content: Text('cancel_order_confirm'.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('keep_order'.tr),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text(
              'cancel_order'.tr,
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _orderController.cancelOrder(id: widget.id);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final o = _orderController.orderDetails.value;
      final cancelling = _orderController.isCancelling.value;
      return _buildBody(o, cancelling);
    });
  }

  Widget _buildBody(Order? o, bool cancelling) {
    return Scaffold(
      appBar: AppBar(title: Text(o?.number ?? 'order_details'.tr)),
      body: o == null
          ? (_orderController.detailsErrorMessage.value.isNotEmpty
          ? ErrorView(
        message: _orderController.detailsErrorMessage.value,
        onRetry: _load,
      )
          : const Center(child: CircularProgressIndicator()))
          : RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: centeredPadding(
            MediaQuery.sizeOf(context).width,
            maxWidth: Responsive.readingMaxWidth,
            top: 8,
            bottom: 40 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            _StatusHero(o),
            const SizedBox(height: 20),
            _Card(
              title: 'order_progress'.tr,
              child: _Timeline(
                o.timeline,
                cancelled: o.status == 'cancelled',
              ),
            ),
            _Card(
              title: 'items_count'.trParams({'count': '${o.itemsCount}'}),
              child: Column(
                children: o.items
                    .map(
                      (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: i.productId == null
                          ? null
                          : () => Get.to(
                            () => ProductDetailsScreen(
                          id: i.productId!,
                        ),
                      ),
                      child: Row(
                        children: [
                          NetImage(
                            i.image,
                            width: 58,
                            height: 68,
                            radius: AppRadius.sm,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  i.name,
                                  textDirection: Fmt.dirOf(i.name),
                                  textAlign: Fmt.alignOf(i.name),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Wrap(
                                  crossAxisAlignment:
                                  WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      '${i.quantity} × ${Fmt.money(i.price)}',
                                      style: TextStyle(
                                        color: AppColors.muted,
                                        fontSize: 12.5.sp,
                                      ),
                                    ),
                                    if (i.options['size'] != null)
                                      Text(
                                        '  ·  ${i.options['size']}',
                                        style: TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 12.5.sp,
                                        ),
                                      ),
                                    if (i.options['color'] !=
                                        null) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: Fmt.hex(
                                            i.options['color'],
                                          ),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.line,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            Fmt.money(i.total),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                    .toList(),
              ),
            ),
            _Card(
              title: 'delivery'.tr,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Info(Icons.person_outline_rounded, o.customerName),
                  _Info(Icons.phone_outlined, o.phone, ltr: true),
                  _Info(Icons.location_on_outlined, o.address),
                  if (o.notes != null)
                    _Info(Icons.sticky_note_2_outlined, o.notes!),
                  _Info(Icons.payments_outlined, o.paymentLabel),
                ],
              ),
            ),
            _Card(
              title: 'payment'.tr,
              child: Column(
                children: [
                  _Row('subtotal'.tr, Fmt.money(o.subtotal)),
                  if (o.discount > 0)
                    _Row(
                      o.couponCode != null
                          ? 'discount_with_code'.trParams({'code': o.couponCode!})
                          : 'discount'.tr,
                      Fmt.minus(o.discount),
                      color: AppColors.success,
                    ),
                  _Row('delivery'.tr, Fmt.money(o.deliveryFee)),
                  const Divider(height: 20),
                  _Row('total'.tr, Fmt.money(o.total), bold: true),
                ],
              ),
            ),
            if (o.canCancel)
              OutlinedButton.icon(
                onPressed: cancelling ? null : _cancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.danger),
                ),
                icon: const Icon(Icons.close_rounded),
                label: Text(cancelling ? 'cancelling'.tr : 'cancel_order'.tr),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusHero extends StatelessWidget {
  const _StatusHero(this.o);

  final Order o;

  @override
  Widget build(BuildContext context) {
    final color = orderStatusColor(o.status);
    final message = switch (o.status) {
      'pending' => 'status_msg_pending'.tr,
      'confirmed' => 'status_msg_confirmed'.tr,
      'preparing' => 'status_msg_preparing'.tr,
      'shipped' => 'status_msg_shipped'.tr,
      'delivered' => 'status_msg_delivered'.tr,
      _ => 'status_msg_cancelled'.tr,
    };
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(orderStatusIcon(o.status), color: color, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  o.statusLabel,
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  message,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 13.sp,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  Fmt.dateTime(o.createdAt),
                  style: TextStyle(
                    color: AppColors.subtle,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline(this.steps, {required this.cancelled});

  final List<TimelineStep> steps;
  final bool cancelled;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Column(
      children: List.generate(steps.length, (i) {
        final s = steps[i];
        final isLast = i == steps.length - 1;
        final color = s.status == 'cancelled'
            ? AppColors.danger
            : (s.done ? primary : AppColors.line);
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: s.done ? color : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: 2),
                    ),
                    child: s.done
                        ? Icon(
                      s.status == 'cancelled'
                          ? Icons.close_rounded
                          : Icons.check_rounded,
                      size: 15,
                      color: Colors.white,
                    )
                        : null,
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        color: steps[i + 1].done ? primary : AppColors.line,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.label,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: s.done ? AppColors.ink : AppColors.subtle,
                        ),
                      ),
                      if (s.at != null)
                        Text(
                          Fmt.dateTime(s.at),
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 12.sp,
                          ),
                        ),
                      if (s.note != null) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.sand,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Text(
                            s.note!,
                            style: TextStyle(fontSize: 12.5.sp),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      boxShadow: AppShadows.soft,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16.sp),
        ),
        const SizedBox(height: 14),
        child,
      ],
    ),
  );
}

class _Info extends StatelessWidget {
  const _Info(this.icon, this.text, {this.ltr = false});

  final IconData icon;
  final String text;
  final bool ltr;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Icon(icon, size: 19, color: AppColors.muted),
        const SizedBox(width: 10),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(text, textDirection: ltr ? TextDirection.ltr : null),
          ),
        ),
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.color, this.bold = false});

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
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color ?? AppColors.ink,
            fontWeight: bold ? FontWeight.w600 : FontWeight.w600,
            fontSize: (bold ? 16 : 14).sp,
          ),
        ),
      ],
    ),
  );
}