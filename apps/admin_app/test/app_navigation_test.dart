import 'package:admin_app/app/app.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../modules/design_system/test/support/package_assets.dart';

class _MockSessionBloc extends Mock implements StaffSessionBloc {}

void main() {
  usePackageAssets();

  late _MockSessionBloc sessionBloc;

  setUpAll(
    () => registerFallbackValue(const StaffSessionEvent.checkRequested()),
  );

  setUp(() async {
    await sl.reset();
    sessionBloc = _MockSessionBloc();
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

  Future<CoreNavigationBloc> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const App());
    await tester.pump(const Duration(milliseconds: 100));
    clearInteractions(sessionBloc);
    return tester.element(find.byType(MaterialApp)).read<CoreNavigationBloc>();
  }

  testWidgets('a logout command signs the staff member out', (tester) async {
    final navigation = await pumpApp(tester);

    navigation.add(const CoreNavigationEvent.loggedOut());
    await tester.pump(const Duration(milliseconds: 100));

    verify(
      () => sessionBloc.add(const StaffSessionEvent.signOutRequested()),
    ).called(1);
    verifyNever(
      () => sessionBloc.add(const StaffSessionEvent.checkRequested()),
    );
  });

  testWidgets('an authenticated command checks the session', (tester) async {
    final navigation = await pumpApp(tester);

    navigation.add(const CoreNavigationEvent.authenticated());
    await tester.pump(const Duration(milliseconds: 100));

    verify(
      () => sessionBloc.add(const StaffSessionEvent.checkRequested()),
    ).called(1);
    verifyNever(
      () => sessionBloc.add(const StaffSessionEvent.signOutRequested()),
    );
  });
}
