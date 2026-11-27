import 'package:admin_app/app/app.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../modules/design_system/test/support/package_assets.dart';

void main() {
  usePackageAssets();

  setUpAll(() => registerFallbackValue(Future<void>.value));

  setUp(() async {
    await sl.reset();
    final sessionBloc = _MockSessionBloc();
    when(() => sessionBloc.state).thenReturn(const SessionState());
    when(
      () => sessionBloc.stream,
    ).thenAnswer((_) => const Stream<SessionState>.empty());
    when(sessionBloc.close).thenAnswer((_) async {});
    final apiClientFactory = _MockApiClientFactory();
    when(
      () => apiClientFactory.registerUnauthorizedHandler(any()),
    ).thenReturn(null);
    when(
      () => apiClientFactory.unregisterUnauthorizedHandler(any()),
    ).thenReturn(null);
    sl
      ..registerSingleton<ApiClientFactory>(apiClientFactory)
      ..registerFactory<SessionBloc>(() => sessionBloc)
      ..registerSingleton<Talker>(Talker());
  });

  tearDown(sl.reset);

  testWidgets('App uses the light and dark Kezin themes and the system', (
    tester,
  ) async {
    await tester.pumpWidget(const App());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme, KezinTheme.light());
    expect(app.darkTheme, KezinTheme.dark());
    expect(app.themeMode, ThemeMode.system);
    expect(app.locale, isNull);
  });
}

class _MockSessionBloc extends Mock implements SessionBloc {}

class _MockApiClientFactory extends Mock implements ApiClientFactory {}
