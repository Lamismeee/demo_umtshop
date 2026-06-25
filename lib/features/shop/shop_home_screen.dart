import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/demo_scope.dart';
import '../../app/router/app_routes.dart';
import '../../app/state/demo_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/money.dart';
import '../../data/demo_data.dart';
import '../../domain/models/product.dart';
import '../../shared/widgets/product_artwork.dart';
import '../../shared/widgets/ui_widgets.dart';

class ShopHomeScreen extends StatefulWidget {
  const ShopHomeScreen({super.key});

  @override
  State<ShopHomeScreen> createState() => _ShopHomeScreenState();
}

class _ShopHomeScreenState extends State<ShopHomeScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = DemoScope.of(context).store;
    if (_searchController.text != store.search) {
      _searchController.text = store.search;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = DemoScope.of(context).store;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final products = store.filteredProducts;
        final featured = store.featuredProducts;

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: const AppTitle('UMT Shop', size: 20),
          ),
          body: AppBackground(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppTitle('Sản phẩm nổi bật', size: 18, color: AppTheme.primary),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 220,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: featured.length,
                            itemBuilder: (context, index) => _FeaturedCard(
                              product: featured[index],
                              onTap: () => _openProduct(context, featured[index]),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                onChanged: store.updateSearch,
                                decoration: InputDecoration(
                                  hintText: 'Tìm kiếm sản phẩm...',
                                  prefixIcon: const Icon(Icons.search),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () => _showFilterSheet(context, store),
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppTheme.primary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.tune, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 42,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: categories.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final category = categories[index];
                              final selected = store.selectedCategory == category;
                              return ChoiceChip(
                                label: Text(category),
                                selected: selected,
                                onSelected: (_) => store.applyFilter(
                                  category: category,
                                  sortBy: store.sortBy,
                                ),
                                selectedColor: AppTheme.secondary,
                                backgroundColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: selected ? Colors.white : AppTheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                                side: const BorderSide(color: AppTheme.primary),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const AppTitle('Sản phẩm', size: 18, color: AppTheme.primary),
                            Text(
                              '${products.length} kết quả',
                              style: const TextStyle(color: AppTheme.muted),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.68,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _ProductCard(
                        product: products[index],
                        onTap: () => _openProduct(context, products[index]),
                      ),
                      childCount: products.length,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openProduct(BuildContext context, Product product) async {
    final result = await context.push<String>(AppRoutes.productDetail(product.id));
    if (!mounted || result != 'added_to_cart') return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã thêm sản phẩm vào giỏ hàng')),
    );
  }

  void _showFilterSheet(BuildContext context, DemoStore store) {
    String tempSort = store.sortBy;
    String tempCategory = store.selectedCategory;
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateSheet) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 48,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const AppTitle('Bộ lọc & Sắp xếp', size: 18, color: AppTheme.primary),
                  const SizedBox(height: 18),
                  const Text('Sắp xếp theo', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _sortChip('newest', 'Mới nhất', tempSort, setStateSheet, (value) => tempSort = value),
                      _sortChip('price_asc', 'Giá tăng dần', tempSort, setStateSheet, (value) => tempSort = value),
                      _sortChip('price_desc', 'Giá giảm dần', tempSort, setStateSheet, (value) => tempSort = value),
                      _sortChip('name', 'Tên A-Z', tempSort, setStateSheet, (value) => tempSort = value),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text('Danh mục', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categories.map((category) {
                      final selected = tempCategory == category;
                      return ChoiceChip(
                        label: Text(category),
                        selected: selected,
                        onSelected: (_) => setStateSheet(() => tempCategory = category),
                        selectedColor: AppTheme.secondary,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : AppTheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                        side: const BorderSide(color: AppTheme.primary),
                      );
                    }).toList(growable: false),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setStateSheet(() {
                            tempSort = 'newest';
                            tempCategory = 'Tất cả';
                          }),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(50),
                            side: const BorderSide(color: AppTheme.primary, width: 1.6),
                          ),
                          child: const Text('Đặt lại'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryPillButton(
                          text: 'Áp dụng',
                          onPressed: () {
                            store.applyFilter(category: tempCategory, sortBy: tempSort);
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  ChoiceChip _sortChip(
    String value,
    String label,
    String selectedValue,
    StateSetter setStateSheet,
    void Function(String value) onSelected,
  ) {
    final selected = selectedValue == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setStateSheet(() => onSelected(value)),
      selectedColor: AppTheme.secondary,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppTheme.primary,
        fontWeight: FontWeight.w700,
      ),
      side: const BorderSide(color: AppTheme.primary),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({
    required this.product,
    required this.onTap,
  });

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(8),
      onTap: onTap,
      child: SizedBox(
        width: 150,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                const SizedBox(height: 128, width: 150),
                Positioned.fill(
                  child: ProductArtwork(label: product.label, size: 128),
                ),
                Positioned(
                  left: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.secondary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Nổi bật',
                      style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      'Đã bán ${product.totalSold}',
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(
              formatVnd(product.price),
              style: const TextStyle(
                color: AppTheme.accent,
                fontWeight: FontWeight.w700,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.onTap,
  });

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: ProductArtwork(label: product.label, size: 150, borderRadius: 12),
          ),
          const SizedBox(height: 10),
          Text(
            product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontStyle: FontStyle.italic,
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Text(
                  formatVnd(product.price),
                  style: const TextStyle(
                    color: AppTheme.accent,
                    fontWeight: FontWeight.w700,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: AppTheme.accent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.shopping_basket_outlined, color: Colors.white, size: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
