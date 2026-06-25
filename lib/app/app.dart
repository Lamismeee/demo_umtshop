import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import 'demo_scope.dart';
import 'router/app_router.dart';
import 'router/deep_link_controller.dart';
import 'state/demo_store.dart';

class A08NavigationDemoApp extends StatefulWidget {
  const A08NavigationDemoApp({super.key});

  @override
  State<A08NavigationDemoApp> createState() => _A08NavigationDemoAppState();
}

class _A08NavigationDemoAppState extends State<A08NavigationDemoApp> {
  late final DemoStore _store;
  late final GoRouter _router;
  late final DeepLinkController _deepLinkController;

  @override
  void initState() {
    super.initState();
    _store = DemoStore();
    _router = createRouter(_store);
    _deepLinkController = DeepLinkController(_router);
    _deepLinkController.init();
  }

  @override
  void dispose() {
    _deepLinkController.dispose();
    _router.dispose();
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DemoScope(
      store: _store,
      deepLinkController: _deepLinkController,
      child: MaterialApp.router(
        title: 'A08 Navigation Demo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
      ),
    );
  }
}
