import 'package:auto_route/auto_route.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

PageInfo _page(String name, Widget Function(RouteData<dynamic>) build) =>
    PageInfo(name, builder: build);

class _Router extends RootStackRouter {
  _Router() {
    final tab = _page('TabRoute', (_) => const AutoRouter());
    final shell = _page('ShellRoute', (_) => const AutoRouter());
    final profile = _page('ProfileRoute', (_) => const Text('profile'));
    final edit = _page('EditRoute', (_) => const Text('edit'));
    final settings = _page('SettingsRoute', (_) => const Text('settings'));
    _routes = [
      AutoRoute(page: settings, path: '/settings'),
      AutoRoute(
        page: tab,
        path: '/',
        initial: true,
        children: [
          // The empty-path shell inside the tab, as the Profile tab has.
          AutoRoute(
            page: shell,
            path: '',
            initial: true,
            children: [
              AutoRoute(page: profile, path: '', initial: true),
              AutoRoute(page: edit, path: 'edit'),
            ],
          ),
        ],
      ),
    ];
  }

  late final List<AutoRoute> _routes;

  @override
  List<AutoRoute> get routes => _routes;
}

Future<_Router> _pump(WidgetTester tester) async {
  final router = _Router();
  await tester.pumpWidget(MaterialApp.router(routerConfig: router.config()));
  await tester.pumpAndSettle();
  return router;
}

void main() {
  testWidgets('pushRootPath opens the root route from inside a nested shell', (
    tester,
  ) async {
    final router = await _pump(tester);
    expect(find.text('profile'), findsOneWidget);

    final inner = tester.element(find.text('profile')).router;
    await inner.pushRootPath('/settings');
    await tester.pumpAndSettle();

    expect(find.text('settings'), findsOneWidget);
    router.dispose();
  });
}
