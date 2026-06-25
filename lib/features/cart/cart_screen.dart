import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/demo_scope.dart';
import '../../app/router/app_routes.dart';
import '../../app/state/demo_store.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/money.dart';
import '../../shared/widgets/product_artwork.dart';
import '../../shared/widgets/ui_widgets.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = DemoScope.of(context).store;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const AppTitle('Giỏ hàng', size: 20)),
          body: AppBackground(
            child: store.cartItems.isEmpty
                ? const Center(child: Text('Giỏ hàng trống'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 120, top: 8),
                    itemCount: store.cartItems.length,
                    itemBuilder: (context, index) {
                      final item = store.cartItems[index];
                      return AppCard(
                        child: Row(
                          children: [
                            ProductArtwork(label: item.product.label, size: 78),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.name,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                  if (item.product.variantHint != null) ...[
                                    const SizedBox(height: 2),
                                    Text(item.product.variantHint!, style: const TextStyle(color: AppTheme.muted)),
                                  ],
                                  const SizedBox(height: 4),
                                  Text(
                                    formatVnd(item.product.price),
                                    style: const TextStyle(
                                      color: AppTheme.accent,
                                      fontWeight: FontWeight.w700,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                IconButton(
                                  onPressed: () => store.removeCartItem(item.product.id),
                                  icon: const Icon(Icons.delete_outline, color: AppTheme.accent),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppTheme.primary),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        onPressed: item.quantity > 1
                                            ? () => store.updateCartQuantity(item.product.id, item.quantity - 1)
                                            : null,
                                        icon: const Icon(Icons.remove, size: 18),
                                      ),
                                      Text('${item.quantity}'),
                                      IconButton(
                                        onPressed: () => store.updateCartQuantity(item.product.id, item.quantity + 1),
                                        icon: const Icon(Icons.add, size: 18),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          bottomNavigationBar: store.cartItems.isEmpty
              ? null
              : SafeArea(
                  top: false,
                  child: Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            const AppTitle('Tổng cộng', size: 18, color: AppTheme.primary),
                            const Spacer(),
                            Text(
                              formatVnd(store.cartTotal),
                              style: const TextStyle(
                                color: AppTheme.accent,
                                fontWeight: FontWeight.w700,
                                fontStyle: FontStyle.italic,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        PrimaryPillButton(
                          text: 'Thanh toán',
                          onPressed: () => _showCheckoutSheet(context, store),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  void _showCheckoutSheet(BuildContext context, DemoStore store) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppTitle('Chọn phương thức thanh toán', size: 18, color: AppTheme.primary),
              const SizedBox(height: 18),
              const _PaymentRow(
                title: 'Tiền mặt (COD)',
                icon: Icons.money,
                selected: true,
              ),
              const SizedBox(height: 10),
              const _PaymentRow(
                title: 'Chuyển khoản ngân hàng',
                subtitle: 'Đang bảo trì',
                icon: Icons.account_balance,
              ),
              const SizedBox(height: 10),
              const _PaymentRow(
                title: 'Ví điện tử',
                subtitle: 'Đang bảo trì',
                icon: Icons.account_balance_wallet,
              ),
              const SizedBox(height: 22),
              PrimaryPillButton(
                text: 'Xác nhận thanh toán',
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  final order = store.checkout();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đặt hàng thành công!'),
                      backgroundColor: AppTheme.success,
                    ),
                  );
                  context.push(AppRoutes.qrTicket(order.id));
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({
    required this.title,
    required this.icon,
    this.selected = false,
    this.subtitle,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppTheme.primary : AppTheme.muted;
    return Row(
      children: [
        Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_off,
          color: color,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: color, fontSize: 16)),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: const TextStyle(color: AppTheme.accent, fontSize: 12),
                ),
            ],
          ),
        ),
        Icon(icon, color: color),
      ],
    );
  }
}
