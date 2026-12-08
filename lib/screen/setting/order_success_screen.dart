import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:souqna_anaqa/utils/helpers.dart';
import 'package:souqna_anaqa/utils/app_colors.dart';
import 'package:souqna_anaqa/utils/responsive.dart';
import 'package:souqna_anaqa/models/order.dart';
import 'package:souqna_anaqa/screen/setting/order_details_screen.dart';

/// Success screen after placing an order.
class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // Fills the screen (Spacer works) and scrolls if space is tight.
        child: LayoutBuilder(
          // Max width before IntrinsicHeight so height is computed on the real width.
          builder: (context, constraints) => SingleChildScrollView(
            child: MaxWidthBox(
              maxWidth: Responsive.formMaxWidth,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        const Spacer(),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.elasticOut,
                          builder: (_, v, child) =>
                              Transform.scale(scale: v, child: child),
                          child: Container(
                            width: 130.r,
                            height: 130.r,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.sand,
                            ),
                            child: Center(
                              child: CircleAvatar(
                                radius: 44.r,
                                backgroundColor: AppColors.primary,
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 48.r,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          'order_received'.tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 26.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'order_thanks'.tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.muted, height: 1.7),
                        ),
                        const SizedBox(height: 26),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            boxShadow: AppShadows.soft,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'order_number'.tr,
                                      style: TextStyle(
                                        color: AppColors.muted,
                                        fontSize: 12.5.sp,
                                      ),
                                    ),
                                    Text(
                                      order.number,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 18.sp,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'total'.tr,
                                    style: TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 12.5.sp,
                                    ),
                                  ),
                                  Text(
                                    Fmt.money(order.total),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 18.sp,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        FilledButton(
                          onPressed: () {
                            Get.until((route) => route.isFirst);
                            Get.to(() => OrderDetailsScreen(id: order.id));
                          },
                          child: Text('track_order'.tr),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: () => Get.until((route) => route.isFirst),
                          child: Text('continue_shopping'.tr),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}