import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

class DeepLinkController {
  DeepLinkController(this.router);

  final GoRouter router;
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
    final fullPath = routeForUri(uri);
    if (fullPath == null) {
      return;
    }
    router.go(fullPath);
  }

  @visibleForTesting
  static String? routeForUri(Uri uri) {
    if (uri.scheme == 'http' || uri.scheme == 'https') {
      if (uri.fragment.startsWith('/')) {
        return uri.fragment;
      }

      final path = uri.path.isEmpty ? '/' : uri.path;
      if (path == '/') {
        return null;
      }
      return uri.hasQuery ? '$path?${uri.query}' : path;
    }

    final segments = <String>[];
    if (uri.host.isNotEmpty) {
      segments.add(uri.host);
    }
    segments.addAll(uri.pathSegments.where((segment) => segment.isNotEmpty));
    final path = segments.isEmpty ? '/' : '/${segments.join('/')}';
    return uri.hasQuery ? '$path?${uri.query}' : path;
  }

  void simulate(String rawUri) {
    openUri(Uri.parse(rawUri));
  }

  void dispose() {
    _subscription?.cancel();
  }
}
