import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/demo_scope.dart';
import '../../app/router/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ui_widgets.dart';

class CanteenScreen extends StatefulWidget {
  const CanteenScreen({super.key});

  @override
  State<CanteenScreen> createState() => _CanteenScreenState();
}

class _CanteenScreenState extends State<CanteenScreen> {
  final List<_RouteCardData> _stack = [
    const _RouteCardData(
      name: 'ShopHomeScreen',
      path: '/shop',
      color: AppTheme.primary,
      icon: Icons.storefront_rounded,
    ),
  ];

  int _selectedRouteIndex = 0;
  String _parameterExample = '/shop/product/p001';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppTitle('A08 Routing Lab', size: 20)),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 20),
          children: [
            const SectionHeader(
              title: 'Trực quan hóa theo slide A08',
              subtitle:
                  'Tab này gom các demo nhỏ cho Navigator stack, go_router, ShellRoute, redirect, parameter và deep link.',
              icon: Icons.school_rounded,
            ),
            _SlideProgressCard(selectedIndex: _selectedRouteIndex),
            const _MandatoryNavigationCoverageCard(),
            const _Navigator2RouterLab(),
            _NavigatorStackLab(
              stack: _stack,
              onPushDetail: () => _pushRoute(
                const _RouteCardData(
                  name: 'ProductDetailScreen',
                  path: '/shop/product/p001',
                  color: AppTheme.accent,
                  icon: Icons.inventory_2_rounded,
                ),
              ),
              onPushCart: () => _pushRoute(
                const _RouteCardData(
                  name: 'CartScreen',
                  path: '/cart',
                  color: Color(0xFF7357D5),
                  icon: Icons.shopping_cart_rounded,
                ),
              ),
              onPushQr: () => _pushRoute(
                const _RouteCardData(
                  name: 'QrTicketScreen',
                  path: '/qr/order_shop_001',
                  color: AppTheme.success,
                  icon: Icons.qr_code_rounded,
                ),
              ),
              onPop: _popRoute,
              onReset: _resetStack,
            ),
            _GoRouterCommandLab(
              selectedIndex: _selectedRouteIndex,
              onSelected: (value) =>
                  setState(() => _selectedRouteIndex = value),
            ),
            _RouteMapCard(),
            _ParameterLab(
              selectedPath: _parameterExample,
              onPathChanged: (path) => setState(() => _parameterExample = path),
            ),
            const _RedirectLab(),
            _DeepLinkLab(),
            const _CodeConnectionCard(),
          ],
        ),
      ),
    );
  }

  void _pushRoute(_RouteCardData route) {
    setState(() {
      _stack.add(route);
    });
  }

  void _popRoute() {
    if (_stack.length == 1) return;
    setState(() {
      _stack.removeLast();
    });
  }

  void _resetStack() {
    setState(() {
      _stack
        ..clear()
        ..add(
          const _RouteCardData(
            name: 'ShopHomeScreen',
            path: '/shop',
            color: AppTheme.primary,
            icon: Icons.storefront_rounded,
          ),
        );
    });
  }
}

class _SlideProgressCard extends StatelessWidget {
  const _SlideProgressCard({required this.selectedIndex});

  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    final items = [
      ('1-8', 'Navigator\nStack'),
      ('9-12', 'Push/Pop\nResult'),
      ('13-16', 'Router 2.0\nState'),
      ('17-19', 'go_router\nShellRoute'),
      ('20', 'Deep\nLinking'),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppTitle('Bản đồ 20 slide', size: 18, color: AppTheme.primary),
          const SizedBox(height: 12),
          Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final active = index <= selectedIndex;
              return Expanded(
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: active ? AppTheme.primary : Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        item.$1,
                        style: TextStyle(
                          color: active ? Colors.white : AppTheme.muted,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.$2,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 11, height: 1.1),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _MandatoryNavigationCoverageCard extends StatelessWidget {
  const _MandatoryNavigationCoverageCard();

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        'Navigator 1.0',
        'Navigator.push + MaterialPageRoute + pop(result)',
        'profile_screen.dart'
      ),
      (
        'Navigator 2.0',
        'RouterDelegate + RouteInformationParser + MaterialPage stack',
        'navigator2_lab_screen.dart'
      ),
      (
        'go_router',
        'GoRouter + GoRoute + ShellRoute + redirect + parameters',
        'app_router.dart'
      ),
      (
        'Deep link',
        'app_links + getInitialLink + uriLinkStream + router.go',
        'deep_link_controller.dart'
      ),
    ];

    return Column(
      children: [
        const SectionHeader(
          title: '0. Khung bat buoc',
          subtitle:
              'Bon muc nay deu co code demo that trong project, khong chi la noi dung thuyet minh.',
          icon: Icons.fact_check_rounded,
        ),
        AppCard(
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                _CoverageRow(
                  title: items[i].$1,
                  detail: items[i].$2,
                  file: items[i].$3,
                ),
                if (i != items.length - 1) const Divider(height: 18),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _TinyActionButton(
                    label: 'Run Navigator 1.0',
                    icon: Icons.open_in_new_rounded,
                    onTap: () => _openNavigator1Demo(context),
                  ),
                  _TinyActionButton(
                    label: 'Run Navigator 2.0',
                    icon: Icons.account_tree_rounded,
                    onTap: () => context.push(AppRoutes.navigator2Lab),
                  ),
                  _TinyActionButton(
                    label: 'Run go_router pop',
                    icon: Icons.route_rounded,
                    onTap: () => _openGoRouterPopDemo(context),
                  ),
                  _TinyActionButton(
                    label: 'Run deep link QR',
                    icon: Icons.link_rounded,
                    onTap: () => DemoScope.of(context)
                        .deepLinkController
                        .simulate('myapp://qr/order_shop_001'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openNavigator1Demo(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const _Navigator1ActionScreen()),
    );
    if (result == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Navigator 1.0 result: $result')));
  }

  Future<void> _openGoRouterPopDemo(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await context.push<String>(AppRoutes.goRouterPopLab);
    if (result == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('go_router pop result: $result')));
  }
}

class _Navigator2RouterLab extends StatelessWidget {
  const _Navigator2RouterLab();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SectionHeader(
          title: 'Navigator 2.0 rieng',
          subtitle:
              'Mo man hinh demo rieng de thay RouterDelegate dieu khien Navigator(pages: ...) bang app state.',
          icon: Icons.account_tree_rounded,
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Phan nay tach rieng voi go_router de dam bao demo co Navigator 2.0 thuan: RouteInformationParser -> RouterDelegate -> MaterialPage.',
              ),
              const SizedBox(height: 12),
              PrimaryPillButton(
                text: 'Mo Navigator 2.0 Lab',
                onPressed: () => context.push(AppRoutes.navigator2Lab),
              ),
              const SizedBox(height: 12),
              const _CodeMiniBlock(
                title: 'File demo',
                code: 'lib/features/canteen/navigator2_lab_screen.dart',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NavigatorStackLab extends StatelessWidget {
  const _NavigatorStackLab({
    required this.stack,
    required this.onPushDetail,
    required this.onPushCart,
    required this.onPushQr,
    required this.onPop,
    required this.onReset,
  });

  final List<_RouteCardData> stack;
  final VoidCallback onPushDetail;
  final VoidCallback onPushCart;
  final VoidCallback onPushQr;
  final VoidCallback onPop;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SectionHeader(
          title: '1. Navigator Stack',
          subtitle:
              'Nhấn push để đưa route mới lên đỉnh stack. Nhấn pop để đóng route trên cùng.',
          icon: Icons.layers_rounded,
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  InfoBadge(
                      text: 'Stack size: ${stack.length}',
                      icon: Icons.stacked_bar_chart),
                  InfoBadge(
                      text: 'Top: ${stack.last.name}',
                      icon: Icons.arrow_upward),
                ],
              ),
              const SizedBox(height: 14),
              _StackVisualizer(stack: stack),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _TinyActionButton(
                      label: 'push Detail',
                      icon: Icons.add,
                      onTap: onPushDetail),
                  _TinyActionButton(
                      label: 'push Cart',
                      icon: Icons.add_shopping_cart,
                      onTap: onPushCart),
                  _TinyActionButton(
                      label: 'push QR', icon: Icons.qr_code, onTap: onPushQr),
                  _TinyActionButton(
                      label: 'pop', icon: Icons.keyboard_return, onTap: onPop),
                  _TinyActionButton(
                      label: 'reset', icon: Icons.restart_alt, onTap: onReset),
                ],
              ),
              const SizedBox(height: 12),
              const _CodeMiniBlock(
                title: 'Code tương ứng',
                code:
                    'Navigator.push(context, MaterialPageRoute(...));\nNavigator.pop(context, result);',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StackVisualizer extends StatelessWidget {
  const _StackVisualizer({required this.stack});

  final List<_RouteCardData> stack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: List.generate(stack.length, (index) {
          final route = stack[index];
          final reverseIndex = stack.length - 1 - index;
          return Positioned(
            bottom: index * 34.0,
            left: 10 + reverseIndex * 5,
            right: 10 + reverseIndex * 5,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: route.color,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 10,
                      offset: Offset(0, 4)),
                ],
              ),
              child: Row(
                children: [
                  Icon(route.icon, color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          route.name,
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w800),
                        ),
                        Text(route.path,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  if (index == stack.length - 1)
                    const InfoBadge(text: 'TOP', color: Colors.white),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _GoRouterCommandLab extends StatelessWidget {
  const _GoRouterCommandLab({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final commands = [
      _CommandData('context.go', 'Đổi vị trí hiện tại',
          'Dùng cho tab chính hoặc redirect', '/cart', AppTheme.primary),
      _CommandData(
          'context.push',
          'Đẩy route lên stack',
          'Dùng cho detail và nhận result',
          '/shop/product/p001',
          AppTheme.accent),
      _CommandData(
          'context.pop',
          'Đóng route hiện tại',
          'Có thể trả dữ liệu về màn hình trước',
          'added_to_cart',
          AppTheme.success),
      _CommandData(
          'context.replace',
          'Thay route hiện tại',
          'Phù hợp sau splash/onboarding/checkout',
          '/qr/order_shop_001',
          const Color(0xFF7357D5)),
    ];
    final safeIndex = selectedIndex.clamp(0, commands.length - 1).toInt();
    final selected = commands[safeIndex];

    return Column(
      children: [
        const SectionHeader(
          title: '2. go_router commands',
          subtitle:
              'So sánh trực quan context.go, context.push, context.pop và context.replace.',
          icon: Icons.route_rounded,
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(commands.length, (index) {
                  final command = commands[index];
                  final active = selectedIndex == index;
                  return ChoiceChip(
                    selected: active,
                    selectedColor: command.color,
                    backgroundColor: Colors.white,
                    side: BorderSide(color: command.color),
                    label: Text(command.name),
                    labelStyle: TextStyle(
                      color: active ? Colors.white : command.color,
                      fontWeight: FontWeight.w800,
                    ),
                    onSelected: (_) => onSelected(index),
                  );
                }),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: selected.color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: selected.color.withOpacity(0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTitle(selected.name, size: 20, color: selected.color),
                    const SizedBox(height: 8),
                    Text(selected.summary,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(selected.whenToUse),
                    const SizedBox(height: 12),
                    _CodeMiniBlock(
                      title: 'Ví dụ',
                      code: selected.name == 'context.pop'
                          ? "context.pop('${selected.example}');"
                          : "${selected.name}('${selected.example}');",
                    ),
                    const SizedBox(height: 12),
                    PrimaryPillButton(
                      text: 'Chay lenh ${selected.name}',
                      backgroundColor: selected.color,
                      onPressed: () => _runCommand(context, selected),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _runCommand(BuildContext context, _CommandData command) async {
    final messenger = ScaffoldMessenger.of(context);

    switch (command.name) {
      case 'context.go':
        context.go(AppRoutes.cart);
        return;
      case 'context.push':
        await context.push<void>(AppRoutes.productDetail('p001'));
        return;
      case 'context.pop':
        final result = await context.push<String>(AppRoutes.goRouterPopLab);
        if (result == null) return;
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('context.pop returned: $result')),
          );
        return;
      case 'context.replace':
        context.replace(AppRoutes.qrTicket('order_shop_001'));
        return;
    }
  }
}

class _RouteMapCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final routes = [
      ('/login', 'LoginScreen', Icons.login_rounded),
      ('/shop', 'ShopHomeScreen', Icons.storefront_rounded),
      ('/shop/product/:id', 'ProductDetailScreen', Icons.inventory_2_rounded),
      ('/cart', 'CartScreen', Icons.shopping_cart_rounded),
      ('/orders', 'OrdersScreen', Icons.receipt_long_rounded),
      ('/qr/:orderId', 'QrTicketScreen', Icons.qr_code_rounded),
      (
        AppRoutes.navigator2Lab,
        'Navigator2LabScreen',
        Icons.account_tree_rounded
      ),
      (AppRoutes.goRouterPopLab, 'GoRouterPopLabScreen', Icons.route_rounded),
      ('/profile', 'ProfileScreen', Icons.person_rounded),
    ];

    return Column(
      children: [
        const SectionHeader(
          title: '3. Route map UMT',
          subtitle:
              'Route map tập trung giúp tránh gõ sai đường dẫn và dễ thêm guard/deep link.',
          icon: Icons.map_rounded,
        ),
        AppCard(
          child: Column(
            children: [
              for (var i = 0; i < routes.length; i++) ...[
                _RouteRow(
                    path: routes[i].$1,
                    screen: routes[i].$2,
                    icon: routes[i].$3),
                if (i != routes.length - 1) const Divider(height: 16),
              ],
              const SizedBox(height: 12),
              const _CodeMiniBlock(
                title: 'File liên quan',
                code:
                    'lib/app/router/app_routes.dart\nlib/app/router/app_router.dart',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ParameterLab extends StatelessWidget {
  const _ParameterLab({
    required this.selectedPath,
    required this.onPathChanged,
  });

  final String selectedPath;
  final ValueChanged<String> onPathChanged;

  @override
  Widget build(BuildContext context) {
    final productId = _extractProductId(selectedPath);
    final orderId = _extractOrderId(selectedPath);
    final queryDate = Uri.tryParse(selectedPath)?.queryParameters['date'];

    return Column(
      children: [
        const SectionHeader(
          title: '4. Path & query parameters',
          subtitle:
              'Path parameter định danh tài nguyên chính, query parameter phù hợp cho bộ lọc.',
          icon: Icons.data_object_rounded,
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _TinyActionButton(
                    label: '/shop/product/p001',
                    icon: Icons.inventory,
                    onTap: () => onPathChanged('/shop/product/p001'),
                  ),
                  _TinyActionButton(
                    label: '/qr/order_shop_001',
                    icon: Icons.qr_code,
                    onTap: () => onPathChanged('/qr/order_shop_001'),
                  ),
                  _TinyActionButton(
                    label: '/canteen?date=2026-06-25',
                    icon: Icons.calendar_month,
                    onTap: () => onPathChanged('/canteen?date=2026-06-25'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('URL đang phân tích',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(selectedPath,
                        style: const TextStyle(fontFamily: 'monospace')),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        InfoBadge(
                            text: 'productId: ${productId ?? '-'}',
                            icon: Icons.inventory_2),
                        InfoBadge(
                            text: 'orderId: ${orderId ?? '-'}',
                            icon: Icons.receipt_long,
                            color: AppTheme.success),
                        InfoBadge(
                            text: 'date: ${queryDate ?? '-'}',
                            icon: Icons.event,
                            color: AppTheme.accent),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const _CodeMiniBlock(
                title: 'Code lấy parameter',
                code:
                    "final id = state.pathParameters['id'];\nfinal date = state.uri.queryParameters['date'];",
              ),
            ],
          ),
        ),
      ],
    );
  }

  String? _extractProductId(String path) {
    final segments = Uri.tryParse(path)?.pathSegments ?? [];
    if (segments.length == 3 &&
        segments[0] == 'shop' &&
        segments[1] == 'product') {
      return segments[2];
    }
    return null;
  }

  String? _extractOrderId(String path) {
    final segments = Uri.tryParse(path)?.pathSegments ?? [];
    if (segments.length == 2 && segments[0] == 'qr') {
      return segments[1];
    }
    return null;
  }
}

class _RedirectLab extends StatelessWidget {
  const _RedirectLab();

  @override
  Widget build(BuildContext context) {
    final store = DemoScope.of(context).store;
    final steps = [
      ('1', 'User mở route riêng tư', '/qr/order_shop_001'),
      ('2', 'Router kiểm tra auth', 'store.isLoggedIn == ${store.isLoggedIn}'),
      ('3', 'Nếu chưa login', 'return /login + lưu pendingLocation'),
      ('4', 'Sau login', 'consumePendingLocation() -> route cũ'),
    ];

    return Column(
      children: [
        const SectionHeader(
          title: '5. Redirect & auth guard',
          subtitle:
              'Minh họa cách go_router chặn route riêng tư và quay lại intended location sau login.',
          icon: Icons.security_rounded,
        ),
        AppCard(
          child: Column(
            children: [
              for (final step in steps)
                _FlowStep(number: step.$1, title: step.$2, detail: step.$3),
              const SizedBox(height: 8),
              const _CodeMiniBlock(
                title: 'Logic redirect',
                code:
                    'if (!loggedIn && !goingToLogin) return /login;\nif (loggedIn && goingToLogin) return pendingLocation;',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DeepLinkLab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = DemoScope.of(context).deepLinkController;

    return Column(
      children: [
        const SectionHeader(
          title: '6. Deep link simulator',
          subtitle:
              'Không cần adb, có thể bấm nút để giả lập link ngoài app mở thẳng vào màn hình cụ thể.',
          icon: Icons.link_rounded,
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Deep link chuyển URI ngoài app thành route nội bộ rồi gọi router.go(fullPath).',
                style: TextStyle(height: 1.4),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _TinyActionButton(
                    label: 'myapp://shop/product/p001',
                    icon: Icons.open_in_new,
                    onTap: () =>
                        controller.simulate('myapp://shop/product/p001'),
                  ),
                  _TinyActionButton(
                    label: 'myapp://qr/order_shop_001',
                    icon: Icons.qr_code,
                    onTap: () =>
                        controller.simulate('myapp://qr/order_shop_001'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const _CodeMiniBlock(
                title: 'DeepLinkController',
                code:
                    r'final fullPath = uri.hasQuery ? "$path?${uri.query}" : path;'
                    '\nrouter.go(fullPath);',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CodeConnectionCard extends StatelessWidget {
  const _CodeConnectionCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          AppTitle('Code map nhanh', size: 18, color: AppTheme.primary),
          SizedBox(height: 10),
          _MappingLine(
              slide: 'Slide 1-12',
              file: 'profile_screen.dart, canteen_screen.dart',
              note: 'Navigator 1.0, stack, push/pop/result'),
          _MappingLine(
              slide: 'Slide 13-16',
              file: 'app.dart, app_router.dart',
              note: 'MaterialApp.router và Router 2.0'),
          _MappingLine(
              slide: 'Slide 13-16 code moi',
              file: 'navigator2_lab_screen.dart',
              note: 'RouterDelegate va RouteInformationParser chay rieng'),
          _MappingLine(
              slide: 'Slide 17-19',
              file: 'app_router.dart, main_shell.dart',
              note: 'go_router, ShellRoute, redirect, parameter'),
          _MappingLine(
              slide: 'Slide 20',
              file: 'deep_link_controller.dart',
              note: 'app_links và router.go(fullPath)'),
        ],
      ),
    );
  }
}

class _CoverageRow extends StatelessWidget {
  const _CoverageRow({
    required this.title,
    required this.detail,
    required this.file,
  });

  final String title;
  final String detail;
  final String file;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.check_circle_rounded, color: AppTheme.success),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(height: 3),
              Text(detail,
                  style: const TextStyle(color: AppTheme.muted, height: 1.25)),
              const SizedBox(height: 3),
              Text(file,
                  style:
                      const TextStyle(fontFamily: 'monospace', fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Navigator1ActionScreen extends StatelessWidget {
  const _Navigator1ActionScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppTitle('Navigator 1.0 Lab', size: 20)),
      body: AppBackground(
        child: Center(
          child: AppCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppTitle('Navigator.push + MaterialPageRoute',
                    size: 18, color: AppTheme.primary),
                const SizedBox(height: 8),
                const Text(
                  'Man hinh nay duoc mo truc tiep bang Navigator.push. Bam nut de Navigator.pop(context, result).',
                ),
                const SizedBox(height: 14),
                PrimaryPillButton(
                  text: 'Navigator.pop(result)',
                  onPressed: () => Navigator.pop(context, 'navigator_1_result'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteRow extends StatelessWidget {
  const _RouteRow({
    required this.path,
    required this.screen,
    required this.icon,
  });

  final String path;
  final String screen;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(path,
              style: const TextStyle(
                  fontFamily: 'monospace', fontWeight: FontWeight.w700)),
        ),
        const Icon(Icons.arrow_forward_rounded,
            color: AppTheme.muted, size: 18),
        const SizedBox(width: 8),
        SizedBox(
          width: 128,
          child: Text(screen,
              textAlign: TextAlign.right, style: const TextStyle(fontSize: 12)),
        ),
      ],
    );
  }
}

class _FlowStep extends StatelessWidget {
  const _FlowStep({
    required this.number,
    required this.title,
    required this.detail,
  });

  final String number;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppTheme.primary,
            child: Text(number,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(detail,
                    style:
                        const TextStyle(color: AppTheme.muted, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MappingLine extends StatelessWidget {
  const _MappingLine({
    required this.slide,
    required this.file,
    required this.note,
  });

  final String slide;
  final String file;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InfoBadge(text: slide, icon: Icons.slideshow_rounded),
          const SizedBox(height: 5),
          Text(file,
              style: const TextStyle(
                  fontFamily: 'monospace', fontWeight: FontWeight.w700)),
          Text(note,
              style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
        ],
      ),
    );
  }
}

class _CodeMiniBlock extends StatelessWidget {
  const _CodeMiniBlock({
    required this.title,
    required this.code,
  });

  final String title;
  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF10182F),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 6),
          Text(
            code,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'monospace',
              height: 1.35,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _TinyActionButton extends StatelessWidget {
  const _TinyActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.primary,
        side: const BorderSide(color: AppTheme.primary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
    );
  }
}

class _RouteCardData {
  const _RouteCardData({
    required this.name,
    required this.path,
    required this.color,
    required this.icon,
  });

  final String name;
  final String path;
  final Color color;
  final IconData icon;
}

class _CommandData {
  const _CommandData(
    this.name,
    this.summary,
    this.whenToUse,
    this.example,
    this.color,
  );

  final String name;
  final String summary;
  final String whenToUse;
  final String example;
  final Color color;
}
