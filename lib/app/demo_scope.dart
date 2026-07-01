import 'package:flutter/widgets.dart';

import 'router/deep_link_controller.dart';
import 'state/demo_store.dart';
import 'state/navigation_audit_store.dart';

class DemoScope extends InheritedWidget {
  const DemoScope({
    super.key,
    required super.child,
    required this.store,
    required this.audit,
    required this.deepLinkController,
  });

  final DemoStore store;
  final NavigationAuditStore audit;
  final DeepLinkController deepLinkController;

  static DemoScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<DemoScope>();
    assert(scope != null, 'DemoScope not found in widget tree.');
    return scope!;
  }

  @override
  bool updateShouldNotify(DemoScope oldWidget) {
    return store != oldWidget.store ||
        audit != oldWidget.audit ||
        deepLinkController != oldWidget.deepLinkController;
  }
}
