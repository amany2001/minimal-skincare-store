import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:souqna_anaqa/widget/product_grid.dart';
import 'package:souqna_anaqa/utils/responsive.dart';

import 'package:souqna_anaqa/getx_controller/product_getx_controller.dart';
import 'package:souqna_anaqa/preferences/user_getstorage.dart';
import 'package:souqna_anaqa/utils/app_colors.dart';
import 'package:souqna_anaqa/widget/product_card.dart';
import 'package:souqna_anaqa/widget/loading.dart';
import 'package:souqna_anaqa/widget/states.dart';

/// Product list: category, search, or featured, with sorting, filters and infinite scroll.
class ProductScreen extends StatefulWidget {
  const ProductScreen({
    super.key,
    this.title,
    this.categoryId,
    this.featured = false,
    this.sort,
    this.search = false,
  });

  /// null → «Products» باللغة الحالية.
  final String? title;
  final int? categoryId;
  final bool featured;
  final String? sort;
  final bool search;

  @override
  State<ProductScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductScreen> {
  late final bool _isSearch = widget.search;
  late final String _tag = 'products-${DateTime.now().microsecondsSinceEpoch}';
  late final ProductGetxController c = Get.put(
    ProductGetxController(
      categoryId: widget.categoryId,
      featuredOnly: widget.featured,
    ),
    tag: _tag,
  );
  final _search = TextEditingController();
  final _scroll = ScrollController();
  List<String> _recent = UserGetStorage().getRecentSearches()!;

  @override
  void initState() {
    super.initState();
    if (widget.sort != null) c.sort.value = widget.sort!;
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 400) {
        c.fetchProducts(more: true);
      }
    });
  }

  @override
  void dispose() {
    Get.delete<ProductGetxController>(tag: _tag);
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _submitSearch(String value) {
    final q = value.trim();
    c.search(q);
    if (q.isEmpty) return;
    _recent = [q, ..._recent.where((r) => r != q)].take(6).toList();
    UserGetStorage().saveRecentSearches(_recent);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearch
            ? TextField(
          controller: _search,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onSubmitted: _submitSearch,
          onChanged: (v) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'search_products_hint'.tr,
            prefixIcon: const Icon(Icons.search_rounded),
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () {
                _search.clear();
                _submitSearch('');
              },
            ),
          ),
        )
            : Text(widget.title ?? 'products'.tr),
      ),
      body: Column(
        children: [
          _Toolbar(c: c, onFilters: () => _openFilters(context)),
          if (_isSearch && _search.text.isEmpty && _recent.isNotEmpty)
            Padding(
              padding: centeredPadding(
                MediaQuery.sizeOf(context).width,
                top: 4,
                bottom: 8,
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _recent
                    .map(
                      (r) => ActionChip(
                    avatar: const Icon(Icons.history_rounded, size: 16),
                    label: Text(r),
                    onPressed: () {
                      _search.text = r;
                      _submitSearch(r);
                    },
                  ),
                )
                    .toList(),
              ),
            ),
          Expanded(
            child: Obx(() {
              if (c.isLoading.value) return const ProductGridSkeleton();
              if (c.errorMessage.value.isNotEmpty) {
                return ErrorView(
                  message: c.errorMessage.value,
                  onRetry: c.fetchProducts,
                );
              }
              if (c.productsList.isEmpty) {
                return EmptyView(
                  icon: Icons.search_off_rounded,
                  title: 'no_results'.tr,
                  body: c.activeFilters > 0
                      ? 'try_fewer_filters'.tr
                      : 'try_different_search'.tr,
                );
              }
              return RefreshIndicator(
                onRefresh: c.fetchProducts,
                child: ProductGrid(
                  controller: _scroll,
                  bottom: 40 + MediaQuery.paddingOf(context).bottom,
                  itemCount:
                  c.productsList.length + (c.isLoadingMore.value ? 2 : 0),
                  itemBuilder: (_, i) => i >= c.productsList.length
                      ? const ProductCardSkeleton()
                      : ProductCard(c.productsList[i], heroPrefix: _tag),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  void _openFilters(BuildContext context) {
    final min = TextEditingController(
      text: c.minPrice.value?.toStringAsFixed(0) ?? '',
    );
    final max = TextEditingController(
      text: c.maxPrice.value?.toStringAsFixed(0) ?? '',
    );
    var inStock = c.inStockOnly.value;
    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            24 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          // Scrollable so buttons stay visible above the keyboard on short screens.
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    'filter_results'.tr,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'price'.tr,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: min,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(hintText: 'min'.tr),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: max,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(hintText: 'max'.tr),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: inStock,
                  onChanged: (v) => setState(() => inStock = v),
                  title: Text(
                    'in_stock_only'.tr,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          c.minPrice.value = null;
                          c.maxPrice.value = null;
                          c.inStockOnly.value = false;
                          Get.back();
                          c.fetchProducts();
                        },
                        child: Text('clear'.tr),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: () {
                          c.minPrice.value = double.tryParse(min.text);
                          c.maxPrice.value = double.tryParse(max.text);
                          c.inStockOnly.value = inStock;
                          Get.back();
                          c.fetchProducts();
                        },
                        child: Text('show_results'.tr),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      isScrollControlled: true,
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.c, required this.onFilters});

  final ProductGetxController c;
  final VoidCallback onFilters;

  /// (sort, order, مفتاح الترجمة)
  static const _sorts = [
    ('newest', 'desc', 'sort_newest'),
    ('best_selling', 'desc', 'sort_best_selling'),
    ('price', 'asc', 'sort_price_low'),
    ('price', 'desc', 'sort_price_high'),
    ('rating', 'desc', 'sort_top_rated'),
  ];

  @override
  Widget build(BuildContext context) {
    // Natural height instead of a fixed 54: chips grow with the font size.
    return Obx(
          () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Row(
          children: [
            Badge(
              isLabelVisible: c.activeFilters > 0,
              label: Text('${c.activeFilters}'),
              child: ActionChip(
                avatar: const Icon(Icons.tune_rounded, size: 18),
                label: Text('filter'.tr),
                onPressed: onFilters,
              ),
            ),
            const SizedBox(width: 8),
            ..._sorts.map((s) {
              final active = c.sort.value == s.$1 && c.order.value == s.$2;
              return Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  label: Text(s.$3.tr),
                  selected: active,
                  showCheckmark: false,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: active ? Colors.white : AppColors.ink,
                    fontWeight: FontWeight.w500,
                  ),
                  onSelected: (_) => c.setSort(s.$1, s.$2),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}