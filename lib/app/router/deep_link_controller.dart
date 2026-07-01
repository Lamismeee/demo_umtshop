import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../state/navigation_audit_store.dart';

class DeepLinkController {
  DeepLinkController(this.router, this.audit);

  final GoRouter router;
  final NavigationAuditStore audit;
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _subscription;

  Future<void> init() async {
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        openUri(initialUri);
      }

      _subscription = _appLinks.uriLinkStream.listen(
        openUri,
        onError: (Object error) {
          debugPrint('Deep link error: $error');
        },
      );
    } catch (error) {
      debugPrint('Deep link init skipped: $error');
    }
  }

  void openUri(Uri uri) {
    final segments = <String>[];
    if (uri.host.isNotEmpty) {
      segments.add(uri.host);
    }
    segments.addAll(uri.pathSegments.where((segment) => segment.isNotEmpty));
    final path = segments.isEmpty ? '/' : '/${segments.join('/')}';
    final fullPath = uri.hasQuery ? '$path?${uri.query}' : path;
    audit.log(
      kind: NavigationEventKind.deepLink,
      summary: 'deep link',
      from: uri.toString(),
      to: fullPath,
      detail: 'router.go(fullPath)',
    );
    router.go(fullPath);
  }

  void simulate(String rawUri) {
    openUri(Uri.parse(rawUri));
  }

  void dispose() {
    _subscription?.cancel();
  }
}
