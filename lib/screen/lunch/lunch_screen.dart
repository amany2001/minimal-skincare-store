import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:souqna_anaqa/getx_controller/app_getx_controller.dart';
import 'package:souqna_anaqa/getx_controller/user_profile_getx_controller.dart';
import 'package:souqna_anaqa/screen/bottom_nav_bar/main_screen.dart';
import 'package:souqna_anaqa/utils/app_colors.dart';
import 'package:souqna_anaqa/widget/net_image.dart';

/// شاشة البداية: تحمّل هوية المتجر (الاسم، الشعار، اللون) ثم تنتقل للرئيسية.
class LunchScreen extends StatefulWidget {
  const LunchScreen({super.key});

  @override
  State<LunchScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<LunchScreen> {
  String? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    setState(() => _error = null);
    final app = Get.find<AppGetxController>();
    final results = await Future.wait([
      app.fetchStore(),
      Get.find<UserProfileGetxController>().fetchUserProfile(),
      Future.delayed(const Duration(milliseconds: 1400)),
    ]);
    if (results.first == true) {
      Get.offAll(() => const MainScreen(), transition: Transition.fadeIn);
    } else {
      setState(() => _error = app.errorMessage.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppGetxController>();
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: Stack(
        children: [
          Positioned(
            top: -120,
            right: -80,
            child: const _Glow(color: AppColors.stone, size: 340),
          ),
          Positioned(
            bottom: -140,
            left: -100,
            child: const _Glow(color: AppColors.sand, size: 300),
          ),
          // عمود بدل Positioned: في الوضع الأفقي لا يتداخل المؤشر السفلي مع الشعار.
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutBack,
                        builder: (_, v, child) => Opacity(
                          opacity: v.clamp(0, 1),
                          child: Transform.scale(
                            scale: 0.85 + 0.15 * v,
                            child: child,
                          ),
                        ),
                        child: Obx(() {
                          final store = app.store.value;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 112.r,
                                height: 112.r,
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.stone,
                                    width: 1.5,
                                  ),
                                ),
                                child: ClipOval(
                                  child: store?.logo != null
                                      ? NetImage(store!.logo)
                                      : Container(
                                    color: AppColors.sand,
                                    child: const Icon(
                                      Icons.spa_outlined,
                                      color: AppColors.ink,
                                      size: 44,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 22),
                              Text(
                                store?.name ?? 'minimal',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.ink,
                                  fontSize: 30.sp,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                store?.tagline ?? 'tagline_default'.tr,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
                  child: _error == null
                      ? SizedBox(
                    width: 26,
                    height: 26,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                      : Column(
                    children: [
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: _start,
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: AppColors.ink,
                        ),
                        label: Text(
                          'try_again'.tr,
                          style: TextStyle(color: AppColors.ink),
                        ),
                      ),
                    ],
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

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: [color.withValues(alpha: 0.7), color.withValues(alpha: 0)],
      ),
    ),
  );
}