import 'package:flutter_test/flutter_test.dart';

import 'package:a08_navigation_routing_demo/app/router/deep_link_controller.dart';

void main() {
  group('DeepLinkController.routeForUri', () {
    test('uses hash route from web URLs', () {
      final route = DeepLinkController.routeForUri(
        Uri.parse('http://127.0.0.1:8080/#/login'),
      );

      expect(route, '/login');
    });

    test('keeps custom scheme host as a route segment', () {
      final route = DeepLinkController.routeForUri(
        Uri.parse('myapp://shop/product/p001'),
      );

      expect(route, '/shop/product/p001');
    });

    test('ignores web app root URL', () {
      final route = DeepLinkController.routeForUri(
        Uri.parse('http://127.0.0.1:8080/'),
      );

      expect(route, isNull);
    });
  });
}
