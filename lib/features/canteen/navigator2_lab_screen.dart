import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ui_widgets.dart';

class Navigator2LabScreen extends StatefulWidget {
  const Navigator2LabScreen({super.key});

  @override
  State<Navigator2LabScreen> createState() => _Navigator2LabScreenState();
}

class _Navigator2LabScreenState extends State<Navigator2LabScreen> {
  late final Navigator2LabRouteState _routeState;
  late final Navigator2LabRouterDelegate _routerDelegate;
  late final Navigator2LabRouteInformationParser _routeInformationParser;

  @override
  void initState() {
    super.initState();
    _routeState = Navigator2LabRouteState();
    _routerDelegate = Navigator2LabRouterDelegate(_routeState);
    _routeInformationParser = Navigator2LabRouteInformationParser();
  }

  @override
  void dispose() {
    _routerDelegate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppTitle('Navigator 2.0 Lab', size: 20)),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            const AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppTitle('Router / Navigator 2.0 chay that',
                      size: 18, color: AppTheme.primary),
                  SizedBox(height: 8),
                  Text(
                    'Demo nay dung app state de dieu khien Page stack. Khi state doi, RouterDelegate build lai Navigator(pages: ...).',
                  ),
                  SizedBox(height: 10),
                  _CodeMiniBlock(
                    title: 'Thanh phan bat buoc',
                    code:
                        'MaterialApp.router / Router\nRouterDelegate\nRouteInformationParser\nNavigator(pages: [MaterialPage(...)])',
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 520,
              child: Router<Navigator2LabPath>(
                routerDelegate: _routerDelegate,
                routeInformationParser: _routeInformationParser,
                backButtonDispatcher: RootBackButtonDispatcher(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum Navigator2LabPage {
  home,
  detail,
}

class Navigator2LabPath {
  const Navigator2LabPath.home() : page = Navigator2LabPage.home;

  const Navigator2LabPath.detail() : page = Navigator2LabPage.detail;

  final Navigator2LabPage page;
}

class Navigator2LabRouteState extends ChangeNotifier {
  Navigator2LabPage _currentPage = Navigator2LabPage.home;
  String? _messageToDetail;
  String? _returnedResult;

  Navigator2LabPage get currentPage => _currentPage;
  String? get messageToDetail => _messageToDetail;
  String? get returnedResult => _returnedResult;

  void openDetail() {
    _messageToDetail = 'Data from Navigator 2.0 Home';
    _currentPage = Navigator2LabPage.detail;
    notifyListeners();
  }

  void completeDetail(String result) {
    _returnedResult = result;
    _currentPage = Navigator2LabPage.home;
    notifyListeners();
  }

  void showHome() {
    _currentPage = Navigator2LabPage.home;
    notifyListeners();
  }

  void setPath(Navigator2LabPath path) {
    _currentPage = path.page;
    notifyListeners();
  }
}

class Navigator2LabRouterDelegate extends RouterDelegate<Navigator2LabPath>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<Navigator2LabPath> {
  Navigator2LabRouterDelegate(this.routeState) {
    routeState.addListener(notifyListeners);
  }

  final Navigator2LabRouteState routeState;

  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  Navigator2LabPath get currentConfiguration {
    return routeState.currentPage == Navigator2LabPage.detail
        ? const Navigator2LabPath.detail()
        : const Navigator2LabPath.home();
  }

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      pages: [
        MaterialPage<void>(
          key: const ValueKey('Navigator2HomePage'),
          child: _Navigator2HomePage(routeState: routeState),
        ),
        if (routeState.currentPage == Navigator2LabPage.detail)
          MaterialPage<void>(
            key: const ValueKey('Navigator2DetailPage'),
            child: _Navigator2DetailPage(routeState: routeState),
          ),
      ],
      onDidRemovePage: (page) {
        if (page.key == const ValueKey('Navigator2DetailPage')) {
          routeState.showHome();
        }
      },
    );
  }

  @override
  Future<void> setNewRoutePath(Navigator2LabPath configuration) async {
    routeState.setPath(configuration);
  }

  @override
  void dispose() {
    routeState.removeListener(notifyListeners);
    routeState.dispose();
    super.dispose();
  }
}

class Navigator2LabRouteInformationParser
    extends RouteInformationParser<Navigator2LabPath> {
  @override
  Future<Navigator2LabPath> parseRouteInformation(
      RouteInformation routeInformation) async {
    final uri = routeInformation.uri;
    if (uri.pathSegments.contains('detail')) {
      return const Navigator2LabPath.detail();
    }
    return const Navigator2LabPath.home();
  }

  @override
  RouteInformation? restoreRouteInformation(Navigator2LabPath configuration) {
    return RouteInformation(
      uri: Uri.parse(
        configuration.page == Navigator2LabPage.detail
            ? '/navigator2-lab/detail'
            : '/navigator2-lab',
      ),
    );
  }
}

class _Navigator2HomePage extends StatelessWidget {
  const _Navigator2HomePage({required this.routeState});

  final Navigator2LabRouteState routeState;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AppCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppTitle('Home page trong Page stack',
                size: 18, color: AppTheme.primary),
            const SizedBox(height: 8),
            Text('Current app state: ${routeState.currentPage.name}'),
            const SizedBox(height: 6),
            Text(
                'Returned result: ${routeState.returnedResult ?? 'No data yet'}'),
            const SizedBox(height: 14),
            PrimaryPillButton(
              text: 'Doi state -> them Detail MaterialPage',
              onPressed: routeState.openDetail,
            ),
            const SizedBox(height: 12),
            const _CodeMiniBlock(
              title: 'RouterDelegate build',
              code:
                  "pages: [\n  MaterialPage(child: HomePage()),\n  if (state == detail) MaterialPage(child: DetailPage()),\n]",
            ),
          ],
        ),
      ),
    );
  }
}

class _Navigator2DetailPage extends StatelessWidget {
  const _Navigator2DetailPage({required this.routeState});

  final Navigator2LabRouteState routeState;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AppCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppTitle('Detail page duoc tao boi MaterialPage',
                size: 18, color: AppTheme.accent),
            const SizedBox(height: 8),
            Text('Message from Home: ${routeState.messageToDetail ?? '-'}'),
            const SizedBox(height: 14),
            PrimaryPillButton(
              text: 'Tra result -> state ve home',
              backgroundColor: AppTheme.accent,
              onPressed: () =>
                  routeState.completeDetail('Back from Navigator 2.0 detail'),
            ),
            const SizedBox(height: 12),
            const _CodeMiniBlock(
              title: 'State update',
              code:
                  "returnedResult = result;\ncurrentPage = home;\nnotifyListeners();",
            ),
          ],
        ),
      ),
    );
  }
}

class _CodeMiniBlock extends StatelessWidget {
  const _CodeMiniBlock({
    required this.title,
    required this.code,
  });

  final String title;
  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF10182F),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 6),
          Text(
            code,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'monospace',
              height: 1.35,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
