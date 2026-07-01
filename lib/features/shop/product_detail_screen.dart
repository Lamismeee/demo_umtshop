import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/demo_scope.dart';
import '../../app/state/navigation_audit_store.dart';
import '../../app/state/demo_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/money.dart';
import '../../domain/models/product.dart';
import '../../shared/widgets/product_artwork.dart';
import '../../shared/widgets/ui_widgets.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.productId,
  });

  final String productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final store = DemoScope.of(context).store;
    final product = store.productById(widget.productId);

    return Scaffold(
      appBar: AppBar(
        title: const AppTitle('Chi tiết sản phẩm'),
      ),
      body: AppBackground(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  SizedBox(
                    height: 280,
                    child: Center(
                      child: ProductArtwork(label: product.label, size: 240, borderRadius: 0),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.white.withOpacity(0.92),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTitle(product.name, size: 22, color: AppTheme.primary),
                        const SizedBox(height: 6),
                        Text(product.category, style: const TextStyle(color: AppTheme.muted)),
                        const SizedBox(height: 14),
                        Text(
                          formatVnd(product.price),
                          style: const TextStyle(
                            color: AppTheme.accent,
                            fontWeight: FontWeight.w700,
                            fontStyle: FontStyle.italic,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const AppTitle('Mô tả', size: 16, color: AppTheme.primary),
                        const SizedBox(height: 6),
                        Text(
                          product.description,
                          style: const TextStyle(height: 1.5, color: Colors.black87),
                        ),
                        const SizedBox(height: 18),
                        const AppTitle('Biến thể', size: 16, color: AppTheme.primary),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            product.variantLabel ?? 'Mặc định (SL: ${product.stock})',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Kho: ${product.stock}',
                          style: const TextStyle(color: AppTheme.success, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 26),
                        Row(
                          children: [
                            const AppTitle('Số lượng', size: 16, color: AppTheme.primary),
                            const Spacer(),
                            _QuantitySelector(
                              quantity: _quantity,
                              onDecrease: _quantity > 1 ? () => setState(() => _quantity--) : null,
                              onIncrease: _quantity < product.stock ? () => setState(() => _quantity++) : null,
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        _RouteInfoPanel(productId: widget.productId),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: PrimaryPillButton(
                  text: 'Thêm vào giỏ - ${formatVnd(product.price * _quantity)}',
                  backgroundColor: AppTheme.accent,
                  onPressed: () => _addToCart(store, product),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addToCart(DemoStore store, Product product) {
    store.addToCart(product, _quantity);
    DemoScope.of(context).audit.log(
      kind: NavigationEventKind.popResult,
      summary: 'pop',
      from: GoRouterState.of(context).uri.toString(),
      detail: 'result = added_to_cart',
    );
    context.pop('added_to_cart');
  }
}

class _RouteInfoPanel extends StatelessWidget {
  const _RouteInfoPanel({required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary.withOpacity(0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppTitle('Route đang mở', size: 16, color: AppTheme.primary),
          const SizedBox(height: 8),
          const Text(
            '/shop/product/:id',
            style: TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.data_object_rounded, color: AppTheme.secondary, size: 18),
              const SizedBox(width: 8),
              Text(
                "state.pathParameters['id'] = $productId",
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Khối này minh hoạ slide Path parameter: URL mang id sản phẩm, router lấy id rồi truyền vào ProductDetailScreen.',
            style: TextStyle(color: AppTheme.muted, height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _QuantitySelector extends StatelessWidget {
  const _QuantitySelector({
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
  });

  final int quantity;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.primary, width: 1.6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          IconButton(onPressed: onDecrease, icon: const Icon(Icons.remove)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '$quantity',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontStyle: FontStyle.italic,
                fontSize: 18,
              ),
            ),
          ),
          IconButton(onPressed: onIncrease, icon: const Icon(Icons.add)),
        ],
      ),
    );
  }
}
