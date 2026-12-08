import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:souqna_anaqa/widget/product_grid.dart';
import 'package:souqna_anaqa/utils/responsive.dart';

import 'package:souqna_anaqa/getx_controller/user_profile_getx_controller.dart';
import 'package:souqna_anaqa/getx_controller/favorites_getx_controller.dart';
import 'package:souqna_anaqa/widget/product_card.dart';
import 'package:souqna_anaqa/widget/loading.dart';
import 'package:souqna_anaqa/widget/states.dart';
import 'package:souqna_anaqa/screen/bottom_nav_bar/main_screen.dart';
import 'package:souqna_anaqa/screen/auth/login_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FavoritesGetxController favorites = Get.find();
    return Scaffold(
      appBar: AppBar(title: Text('nav_favorites'.tr)),
      body: Obx(() {
        if (!Get.find<UserProfileGetxController>().isLoggedIn) {
          return EmptyView(
            icon: Icons.favorite_border_rounded,
            title: 'save_what_you_love'.tr,
            body: 'signin_to_see_favorites'.tr,
            action: 'sign_in'.tr,
            onAction: () => Get.to(() => const LoginScreen()),
          );
        }
        if (favorites.isLoading.value && favorites.favoritesList.isEmpty) {
          return const ProductGridSkeleton();
        }
        if (favorites.favoritesList.isEmpty) {
          return EmptyView(
            icon: Icons.favorite_border_rounded,
            title: 'no_favorites'.tr,
            body: 'tap_heart_hint'.tr,
            action: 'browse_products'.tr,
            onAction: () => MainScreenController.to.go(0),
          );
        }
        return RefreshIndicator(
          onRefresh: favorites.fetchFavorites,
          child: ProductGrid(
            bottom: Responsive.bottomClearance(context),
            itemCount: favorites.favoritesList.length,
            itemBuilder: (_, i) =>
                ProductCard(favorites.favoritesList[i], heroPrefix: 'fav'),
          ),
        );
      }),
    );
  }
}