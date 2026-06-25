import 'package:flutter/material.dart';

import '../../shared/widgets/ui_widgets.dart';
import '../../core/theme/app_theme.dart';

class CanteenScreen extends StatelessWidget {
  const CanteenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppTitle('Căn tin', size: 20),
      ),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.only(top: 12, bottom: 16),
          children: const [
            AppCard(
              child: _ConceptBlock(
                title: 'Router / Navigator 2.0',
                body: 'Điều hướng được mô tả theo app state, sau đó Navigator build lại stack từ danh sách Page.',
                icon: Icons.account_tree_outlined,
              ),
            ),
            AppCard(
              child: _ConceptBlock(
                title: 'GoRouter trong demo này',
                body: 'App đang dùng route guard cho /login, ShellRoute cho bottom navigation và path parameter cho /shop/product/:id, /qr/:orderId.',
                icon: Icons.route_rounded,
              ),
            ),
            AppCard(
              child: _ConceptBlock(
                title: 'Deep link gợi ý',
                body: 'myapp://shop/product/p001\nmyapp://qr/order_shop_001\nmyapp://canteen?date=2026-06-25',
                icon: Icons.link_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConceptBlock extends StatelessWidget {
  const _ConceptBlock({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTitle(title, size: 16, color: AppTheme.primary),
              const SizedBox(height: 6),
              Text(body, style: const TextStyle(height: 1.45)),
            ],
          ),
        ),
      ],
    );
  }
}
