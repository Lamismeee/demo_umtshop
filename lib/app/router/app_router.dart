import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/login_screen.dart';
import '../../features/canteen/canteen_screen.dart';
import '../../features/canteen/go_router_pop_lab_screen.dart';
import '../../features/canteen/navigator2_lab_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/orders/orders_screen.dart';
import '../../features/orders/qr_ticket_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/shop/product_detail_screen.dart';
import '../../features/shop/shop_home_screen.dart';
import '../../shared/widgets/main_shell.dart';
import '../state/demo_store.dart';
import 'app_routes.dart';

GoRouter createRouter(DemoStore store) {
  return GoRouter(
    initialLocation: AppRoutes.shop,
    refreshListenable: store,
    redirect: (context, state) {
      final loggedIn = store.isLoggedIn;
      final goingToLogin = state.matchedLocation == AppRoutes.login;

      if (!loggedIn && !goingToLogin) {
        store.rememberPendingLocation(state.uri.toString());
        return AppRoutes.login;
      }

      if (loggedIn && goingToLogin) {
        return store.consumePendingLocation();
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.shop,
            builder: (context, state) => const ShopHomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.cart,
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: AppRoutes.canteen,
            builder: (context, state) => const CanteenScreen(),
          ),
          GoRoute(
            path: AppRoutes.orders,
            builder: (context, state) => const OrdersScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.navigator2Lab,
        builder: (context, state) => const Navigator2LabScreen(),
      ),
      GoRoute(
        path: AppRoutes.goRouterPopLab,
        builder: (context, state) => const GoRouterPopLabScreen(),
      ),
      GoRoute(
        path: '/shop/product/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ProductDetailScreen(productId: id);
        },
      ),
      GoRoute(
        path: '/qr/:orderId',
        builder: (context, state) {
          final orderId = state.pathParameters['orderId']!;
          return QrTicketScreen(orderId: orderId);
        },
      ),
    ],
    errorBuilder: (context, state) {
      return Scaffold(
        appBar: AppBar(title: const Text('Không tìm thấy')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                    'Route không hợp lệ hoặc deep link chưa được hỗ trợ.'),
                const SizedBox(height: 12),
                Text(state.uri.toString()),
              ],
            ),
          ),
        ),
      );
    },
  );
}
