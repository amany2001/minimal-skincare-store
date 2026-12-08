import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:souqna_anaqa/getx_controller/language_getx_controller.dart';
import 'package:souqna_anaqa/utils/app_colors.dart';

/// نافذة سفلية لاختيار لغة التطبيق.
void showLanguageSheet() {
  final lang = Get.find<LanguageGetxController>();
  Get.bottomSheet(
    SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                'choose_language'.tr,
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 16),
            for (final (code, name) in LanguageGetxController.languages)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Obx(() {
                  final active = lang.current.value == code;
                  return Material(
                    color: active ? AppColors.primarySoft : Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        side: BorderSide(
                          color: active ? AppColors.primary : AppColors.line,
                        ),
                      ),
                      title: Text(
                        name,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: active ? AppColors.primary : AppColors.ink,
                        ),
                      ),
                      trailing: active
                          ? const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.primary,
                            )
                          : null,
                      onTap: () {
                        Get.back();
                        lang.changeLanguage(code);
                      },
                    ),
                  );
                }),
              ),
          ],
        ),
      ),
    ),
    // Get.bottomSheet does not pick up the theme's sheet color, so set it here.
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    isScrollControlled: true,
  );
}
