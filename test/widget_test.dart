import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:a08_navigation_routing_demo/app/app.dart';
import 'package:a08_navigation_routing_demo/shared/widgets/ui_widgets.dart';

void main() {
  testWidgets('app builds', (WidgetTester tester) async {
    await tester.pumpWidget(const A08NavigationDemoApp());
    expect(find.byType(A08NavigationDemoApp), findsOneWidget);
  });

  testWidgets('adding a product returns home and shows confirmation',
      (tester) async {
    await tester.pumpWidget(const A08NavigationDemoApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PrimaryPillButton).first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gấu bông mascot UMT').first);
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Thêm vào giỏ'));
    await tester.pumpAndSettle();

    expect(find.text('UMT Shop'), findsOneWidget);
    expect(find.text('Đã thêm sản phẩm vào giỏ hàng'), findsOneWidget);
  });

  testWidgets('A08 lab exposes mandatory Navigator 2.0 demo', (tester) async {
    await tester.pumpWidget(const A08NavigationDemoApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PrimaryPillButton).first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('A08 Lab'));
    await tester.pumpAndSettle();

    expect(find.text('0. Khung bat buoc'), findsOneWidget);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mo Navigator 2.0 Lab'));
    await tester.pumpAndSettle();

    expect(find.text('Navigator 2.0 Lab'), findsOneWidget);
    expect(find.textContaining('RouterDelegate'), findsWidgets);
  });

  testWidgets('mandatory A08 actions run real navigation flows',
      (tester) async {
    await tester.pumpWidget(const A08NavigationDemoApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PrimaryPillButton).first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('A08 Lab'));
    await tester.pumpAndSettle();

    expect(find.text('Run Navigator 1.0'), findsOneWidget);
    expect(find.text('Run Navigator 2.0'), findsOneWidget);
    expect(find.text('Run go_router pop'), findsOneWidget);
    expect(find.text('Run deep link QR'), findsOneWidget);

    await tester.ensureVisible(find.text('Run Navigator 1.0'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Run Navigator 1.0'));
    await tester.pumpAndSettle();
    expect(find.text('Navigator 1.0 Lab'), findsOneWidget);

    await tester.tap(find.text('Navigator.pop(result)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Navigator 1.0 result'), findsOneWidget);

    await tester.ensureVisible(find.text('Run go_router pop'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Run go_router pop'));
    await tester.pumpAndSettle();
    expect(find.text('go_router pop Lab'), findsOneWidget);

    await tester.tap(find.text('context.pop("go_router_result")'));
    await tester.pumpAndSettle();
    expect(find.textContaining('go_router pop result'), findsOneWidget);
  });
}
