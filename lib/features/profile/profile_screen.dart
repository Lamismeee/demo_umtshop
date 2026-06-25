import 'package:flutter/material.dart';

import '../../app/demo_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ui_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _navigatorResult;

  @override
  Widget build(BuildContext context) {
    final scope = DemoScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const AppTitle('Tài khoản', size: 20)),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.only(top: 12, bottom: 16),
          children: [
            const AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppTitle('A08 Demo Notes', size: 18, color: AppTheme.primary),
                  SizedBox(height: 8),
                  Text('Phần Shop dùng context.push để mở chi tiết sản phẩm; khi thêm vào giỏ sẽ quay về home và báo thành công.'),
                  SizedBox(height: 4),
                  Text('Phần Cart/Orders dùng /qr/:orderId để minh hoạ path parameter và QR flow.'),
                  SizedBox(height: 4),
                  Text('Route guard đang chặn các route riêng tư nếu chưa đăng nhập.'),
                ],
              ),
            ),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppTitle('Thử deep link', size: 18, color: AppTheme.primary),
                  const SizedBox(height: 8),
                  PrimaryPillButton(
                    text: 'Mở myapp://qr/order_shop_001',
                    onPressed: () => scope.deepLinkController.simulate('myapp://qr/order_shop_001'),
                  ),
                  const SizedBox(height: 10),
                  PrimaryPillButton(
                    text: 'Mở myapp://shop/product/p001',
                    onPressed: () => scope.deepLinkController.simulate('myapp://shop/product/p001'),
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.primary,
                  ),
                ],
              ),
            ),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppTitle('Mini lab Navigator 1.0', size: 18, color: AppTheme.primary),
                  const SizedBox(height: 8),
                  Text('Kết quả trả về: ${_navigatorResult ?? 'Chưa có dữ liệu'}'),
                  const SizedBox(height: 10),
                  PrimaryPillButton(
                    text: 'Push MaterialPageRoute',
                    onPressed: _openNavigatorLab,
                  ),
                ],
              ),
            ),
            AppCard(
              child: PrimaryPillButton(
                text: 'Đăng xuất',
                backgroundColor: AppTheme.accent,
                onPressed: scope.store.logout,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openNavigatorLab() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const _NavigatorLabDetailScreen()),
    );
    if (!mounted) return;
    setState(() => _navigatorResult = result);
  }
}

class _NavigatorLabDetailScreen extends StatelessWidget {
  const _NavigatorLabDetailScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppTitle('Navigator Lab', size: 18)),
      body: AppBackground(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Màn hình này được mở bằng Navigator.push + MaterialPageRoute.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                PrimaryPillButton(
                  text: 'Pop với result',
                  onPressed: () => Navigator.pop(context, 'Hi HomePage! I came back.'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
