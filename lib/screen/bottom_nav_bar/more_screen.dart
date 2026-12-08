import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:souqna_anaqa/getx_controller/user_profile_getx_controller.dart';
import 'package:souqna_anaqa/getx_controller/user_api_controller.dart';
import 'package:souqna_anaqa/utils/app_colors.dart';
import 'package:souqna_anaqa/utils/responsive.dart';
import 'package:souqna_anaqa/widget/states.dart';
import 'package:souqna_anaqa/screen/bottom_nav_bar/main_screen.dart';
import 'package:souqna_anaqa/screen/auth/login_screen.dart';
import 'package:souqna_anaqa/screen/home/store_details_screen.dart';
import 'package:souqna_anaqa/screen/setting/more/edit_profile_screen.dart';
import 'package:souqna_anaqa/screen/setting/order_screen.dart';
import 'package:souqna_anaqa/getx_controller/app_getx_controller.dart';
import 'package:souqna_anaqa/getx_controller/language_getx_controller.dart';
import 'package:souqna_anaqa/widget/language_sheet.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final UserProfileGetxController profile = Get.find();
    return Scaffold(
      appBar: AppBar(
        title: Text('nav_account'.tr),
        actions: [
          IconButton(
            tooltip: 'language'.tr,
            icon: const Icon(Icons.translate_rounded),
            onPressed: showLanguageSheet,
          ),
        ],
      ),
      body: Obx(() {
        final customer = profile.userProfile.value;
        if (customer == null) {
          return EmptyView(
            icon: Icons.person_outline_rounded,
            title: 'welcome_to'.trParams({
              'store':
                  Get.find<AppGetxController>().store.value?.name ?? 'minimal',
            }),
            body: 'signin_benefits'.tr,
            action: 'sign_in'.tr,
            onAction: () => Get.to(() => const LoginScreen()),
          );
        }
        return ListView(
          padding: centeredPadding(
            MediaQuery.sizeOf(context).width,
            maxWidth: Responsive.readingMaxWidth,
            top: 8,
            bottom: Responsive.bottomClearance(context),
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: AppShadows.soft,
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32.r,
                    backgroundColor: AppColors.primarySoft,
                    child: Text(
                      customer.initials,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer.name,
                          style: TextStyle(
                            color: AppColors.ink,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        // The email has no spaces so it can't wrap; ellipsize if too long.
                        Text(
                          customer.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 13.sp,
                          ),
                        ),
                        if (customer.phone != null)
                          Text(
                            customer.phone!,
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 13.sp,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _Tile(
              icon: Icons.receipt_long_outlined,
              title: 'my_orders'.tr,
              subtitle: 'track_your_orders'.tr,
              onTap: () => Get.to(() => const OrderScreen()),
            ),
            _Tile(
              icon: Icons.favorite_border_rounded,
              title: 'nav_favorites'.tr,
              onTap: () => MainScreenController.to.go(3),
            ),
            _Tile(
              icon: Icons.edit_outlined,
              title: 'edit_profile'.tr,
              onTap: () => Get.to(() => const EditProfileScreen()),
            ),
            _Tile(
              icon: Icons.storefront_outlined,
              title: 'about_contact'.tr,
              onTap: () => Get.to(() => const StoreDetailsScreen()),
            ),
            _Tile(
              icon: Icons.translate_rounded,
              title: 'language'.tr,
              subtitle: Get.find<LanguageGetxController>().currentName,
              onTap: showLanguageSheet,
            ),
            const SizedBox(height: 10),
            _Tile(
              icon: Icons.logout_rounded,
              title: 'sign_out'.tr,
              danger: true,
              onTap: () async {
                final ok = await Get.dialog<bool>(
                  AlertDialog(
                    title: Text('sign_out'.tr),
                    content: Text('sign_out_confirm'.tr),
                    actions: [
                      TextButton(
                        onPressed: () => Get.back(result: false),
                        child: Text('cancel'.tr),
                      ),
                      TextButton(
                        onPressed: () => Get.back(result: true),
                        child: Text(
                          'sign_out'.tr,
                          style: TextStyle(color: AppColors.danger),
                        ),
                      ),
                    ],
                  ),
                );
                if (ok == true) await UserApiController().logout();
              },
            ),
          ],
        );
      }),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.ink;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          leading: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: danger
                  ? AppColors.danger.withValues(alpha: 0.08)
                  : AppColors.sand,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: color,
              fontSize: 15.sp,
            ),
          ),
          subtitle: subtitle == null
              ? null
              : Text(
            subtitle!,
            style: TextStyle(fontSize: 12.sp, color: AppColors.muted),
          ),
          trailing: danger
              ? null
              : const Icon(Icons.chevron_right_rounded, color: AppColors.subtle),
        ),
      ),
    );
  }
}