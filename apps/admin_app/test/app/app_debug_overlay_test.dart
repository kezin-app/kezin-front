import 'package:admin_app/app/app.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../modules/design_system/test/support/package_assets.dart';

void main() {
  usePackageAssets();

  setUp(() async {
    await sl.reset();
    final sessionBloc = _MockSessionBloc();
    when(() => sessionBloc.state).thenReturn(const StaffSessionState());
    when(
      () => sessionBloc.stream,
    ).thenAnswer((_) => const Stream<StaffSessionState>.empty());
    when(sessionBloc.close).thenAnswer((_) async {});
    sl
      ..registerFactory<StaffSessionBloc>(() => sessionBloc)
      ..registerSingleton<Talker>(Talker());
  });

  tearDown(sl.reset);

  testWidgets('Talker is offered only with logging, the inspector never', (
    tester,
  ) async {
    // Wide enough for the desktop gate to build the navigator.
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const App());
    await tester.pump(const Duration(milliseconds: 100));

    final overlay = tester.widget<DebugOverlay>(find.byType(DebugOverlay));
    expect(overlay.talkerEnabled, Env.logging.enabled);
    expect(overlay.inspectorEnabled, isFalse);
    expect(overlay.navigatorKey.currentState, isNotNull);
    expect(
      find.text('Open Talker'),
      Env.logging.enabled ? findsOneWidget : findsNothing,
    );
  });
}

class _MockSessionBloc extends Mock implements StaffSessionBloc {}
