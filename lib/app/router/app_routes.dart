class AppRoutes {
  static const login = '/login';
  static const shop = '/shop';
  static const cart = '/cart';
  static const canteen = '/canteen';
  static const navigator2Lab = '/navigator2-lab';
  static const goRouterPopLab = '/go-router-pop-lab';
  static const orders = '/orders';
  static const profile = '/profile';

  static String productDetail(String id) => '/shop/product/$id';
  static String qrTicket(String orderId) => '/qr/$orderId';
}
