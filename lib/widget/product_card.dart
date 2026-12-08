import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:souqna_anaqa/utils/app_colors.dart';
import 'package:souqna_anaqa/utils/helpers.dart';
import 'package:souqna_anaqa/models/product.dart';
import 'package:souqna_anaqa/widget/favorite_icon.dart';
import 'package:souqna_anaqa/widget/net_image.dart';
import 'package:souqna_anaqa/widget/price.dart';
import 'package:souqna_anaqa/screen/home/product_details_screen.dart';

/// Product card: large rounded image, discount, favorite, name, price, rating.
class ProductCard extends StatelessWidget {
  const ProductCard(
      this.product, {
        super.key,
        this.heroPrefix = 'p',
        this.imageAspect = gridImageAspect,
      });

  /// نسب الصور من فيجما: الشبكة 164×195، والقوائم الأفقية 168×220.
  static const gridImageAspect = 164 / 195;
  static const railImageAspect = 168 / 220;

  final Product product;
  final String heroPrefix;
  final double imageAspect;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Get.to(
            () => ProductDetailsScreen(
          id: product.id,
          product: product,
          hero: '$heroPrefix-${product.id}',
        ),
        preventDuplicates: false,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: imageAspect,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Hero(
                    tag: '$heroPrefix-${product.id}',
                    child: NetImage(
                      product.thumb ?? product.image,
                      radius: AppRadius.lg.r,
                    ),
                  ),
                ),
                if (product.discountPercent != null)
                  PositionedDirectional(
                    top: 12,
                    start: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: AppShadows.tiny,
                      ),
                      child: Text(
                        '-${product.discountPercent}%',
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                PositionedDirectional(
                  top: 10,
                  end: 10,
                  child: FavoriteIcon(product, size: 34),
                ),
                if (!product.inStock)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(AppRadius.lg.r),
                      ),
                      alignment: Alignment.center,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.stone,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'sold_out'.tr,
                          style: TextStyle(
                            color: AppColors.ink,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (product.categoryName != null)
            Text(
              product.categoryName!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.sp,
                color: AppColors.subtle,
                letterSpacing: 0.3,
              ),
            ),
          const SizedBox(height: 2),
          // Two lines for the name; row height follows the tallest card.
          Text(
            product.name,
            textDirection: Fmt.dirOf(product.name),
            textAlign: Fmt.alignOf(product.name),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: PriceView(product, size: 14)),
              if (product.ratingCount > 0) ...[
                Icon(
                  Icons.star_rounded,
                  size: 14.sp,
                  color: AppColors.star,
                ),
                const SizedBox(width: 2),
                Text(
                  product.ratingAverage.toStringAsFixed(1),
                  style: TextStyle(fontSize: 12.sp, color: AppColors.muted),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}