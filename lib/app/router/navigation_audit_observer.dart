import 'package:flutter/material.dart';

import '../state/navigation_audit_store.dart';

class NavigationAuditObserver extends NavigatorObserver {
  NavigationAuditObserver(this.audit);

  final NavigationAuditStore audit;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _logNavigate('push', route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _logNavigate('pop', route, previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    audit.log(
      kind: NavigationEventKind.navigate,
      summary: 'replace',
      from: _routeLabel(oldRoute),
      to: _routeLabel(newRoute),
    );
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    audit.log(
      kind: NavigationEventKind.navigate,
      summary: 'remove',
      from: _routeLabel(route),
      to: _routeLabel(previousRoute),
    );
  }

  void _logNavigate(
    String action,
    Route<dynamic> route,
    Route<dynamic>? previousRoute,
  ) {
    audit.log(
      kind: NavigationEventKind.navigate,
      summary: action,
      from: _routeLabel(previousRoute),
      to: _routeLabel(route),
    );
  }

  String? _routeLabel(Route<dynamic>? route) {
    if (route == null) return null;
    final settings = route.settings;
    return settings.name ?? settings.arguments?.toString();
  }
}
