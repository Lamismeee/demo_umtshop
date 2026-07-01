import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/login_screen.dart';
import '../../features/canteen/canteen_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/orders/orders_screen.dart';
import '../../features/orders/qr_ticket_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/shop/product_detail_screen.dart';
import '../../features/shop/shop_home_screen.dart';
import '../../shared/widgets/main_shell.dart';
import '../state/demo_store.dart';
import '../state/navigation_audit_store.dart';
import 'app_routes.dart';
import 'navigation_audit_observer.dart';

GoRouter createRouter(DemoStore store, NavigationAuditStore audit) {
  return GoRouter(
    initialLocation: AppRoutes.shop,
    refreshListenable: store,
    observers: [NavigationAuditObserver(audit)],
    redirect: (context, state) {
      final loggedIn = store.isLoggedIn;
      final goingToLogin = state.matchedLocation == AppRoutes.login;
      final currentLocation = state.uri.toString();

      if (!loggedIn && !goingToLogin) {
        store.rememberPendingLocation(currentLocation);
        audit.log(
          kind: NavigationEventKind.redirect,
          summary: 'redirect',
          from: currentLocation,
          to: AppRoutes.login,
          detail: 'auth guard',
        );
        return AppRoutes.login;
      }

      if (loggedIn && goingToLogin) {
        final target = store.consumePendingLocation();
        audit.log(
          kind: NavigationEventKind.redirect,
          summary: 'redirect',
          from: AppRoutes.login,
          to: target,
          detail: 'after login',
        );
        return target;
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
                const Text('Route không hợp lệ hoặc deep link chưa được hỗ trợ.'),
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
