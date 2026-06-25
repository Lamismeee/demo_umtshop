import 'package:flutter_test/flutter_test.dart';

import 'package:a08_navigation_routing_demo/app/app.dart';

void main() {
  testWidgets('app builds', (WidgetTester tester) async {
    await tester.pumpWidget(const A08NavigationDemoApp());
    expect(find.byType(A08NavigationDemoApp), findsOneWidget);
  });
}
