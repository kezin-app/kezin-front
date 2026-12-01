import 'package:admin_events/admin_events.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';

/// Lets the zero-delay and short animations of a screen finish.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Pumps [child] on a wide desktop window with the module's localizations
/// and a route registry; [registry] is what the screen opens other screens
/// through.
Future<void> pumpEventsScreen(
  WidgetTester tester, {
  required Widget child,
  required List<BlocProvider<dynamic>> providers,
  AdminRouteRegistry? registry,
  Size size = const Size(2200, 2400),
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepositoryProvider<AdminRouteRegistry>.value(
      value: registry ?? AdminRouteRegistry(),
      child: MaterialApp(
        theme: KezinTheme.light(),
        locale: locale,
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          AdminEventsLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: AdminEventsLocalizations.supportedLocales,
        home: Scaffold(
          body: MultiBlocProvider(providers: providers, child: child),
        ),
      ),
    ),
  );
  await settle(tester);
}
