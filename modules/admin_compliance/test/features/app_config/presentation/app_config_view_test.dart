import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/features/app_config/domain/entities/app_config.dart';
import 'package:admin_compliance/src/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:admin_compliance/src/features/app_config/domain/usecases/list_app_versions_use_case.dart';
import 'package:admin_compliance/src/features/app_config/domain/usecases/update_app_version_use_case.dart';
import 'package:admin_compliance/src/features/app_config/presentation/blocs/app_config_actions/app_version_save_bloc.dart';
import 'package:admin_compliance/src/features/app_config/presentation/blocs/app_versions/app_versions_bloc.dart';
import 'package:admin_compliance/src/features/app_config/presentation/widgets/app_config_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/app_config_fixtures.dart';
import '../../../helpers/log_fixtures.dart';
import '../../../helpers/pump_compliance.dart';

class _MockRepository extends Mock implements AppConfigRepository {}

void main() {
  late _MockRepository repository;
  late MockSession session;

  setUpAll(() {
    registerFallbackValue(
      const AppVersionEdit(
        platform: AppPlatform.ios,
        latestVersion: '1.0.0',
        minimumVersion: '1.0.0',
      ),
    );
  });

  setUp(() {
    repository = _MockRepository();
    session = MockSession();
    when(() => session.currentStaff).thenReturn(staffOf(AdminStaffRole.admin));
    when(() => repository.listVersions())
        .thenAnswer((_) async => Right(appVersions().items));
    when(() => repository.updateVersion(any()))
        .thenAnswer((_) async => Right(appConfig()));
  });

  Future<void> pump(WidgetTester tester) async {
    final versions = AppVersionsBloc(
      ListAppVersionsUseCase(repository, session),
    );
    final saveVersion = AppVersionSaveBloc(
      UpdateAppVersionUseCase(repository, session),
    );
    addTearDown(versions.close);
    addTearDown(saveVersion.close);
    await pumpCompliance(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: versions),
          BlocProvider.value(value: saveVersion),
        ],
        child: const AppConfigView(),
      ),
    );
    versions.add(const AppVersionsStartedEvent());
    await settle(tester);
  }

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('shows the versions of each platform and the mandatory note', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('iOS'), findsOneWidget);
    expect(find.text('Android'), findsOneWidget);
    expect(find.text('Web'), findsOneWidget);
    expect(find.text('1.4.0'), findsNWidgets(3));
    expect(find.text('1.3.0'), findsOneWidget);
    expect(
      find.text('Raising the minimum makes the update mandatory'),
      findsOneWidget,
    );
    expect(find.widgetWithText(KezinButton, 'Change'), findsNWidgets(3));
  });

  testWidgets('support reads the versions and changes nothing', (
    tester,
  ) async {
    when(() => session.currentStaff)
        .thenReturn(staffOf(AdminStaffRole.support));
    await pump(tester);
    expect(find.text('1.4.0'), findsNWidgets(3));
    expect(find.widgetWithText(KezinButton, 'Change'), findsNothing);
  });

  testWidgets('an admin sets the versions of a platform', (tester) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Change').first);
    await settle(tester);
    expect(find.text('Versions of iOS'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(KezinTextField, 'Minimum version'),
      '1.3.0',
    );
    await tester.tap(find.widgetWithText(KezinButton, 'Save versions'));
    await settle(tester);
    verify(
      () => repository.updateVersion(
        const AppVersionEdit(
          platform: AppPlatform.ios,
          latestVersion: '1.4.0',
          minimumVersion: '1.3.0',
          storeUrl: 'https://apps.example/ios',
        ),
      ),
    ).called(1);
    expect(find.text('Versions of iOS'), findsNothing);
    // The versions are read again after a save.
    verify(() => repository.listVersions()).called(2);
  });

  testWidgets('a minimum above the latest is refused and the dialog stays', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Change').first);
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(KezinTextField, 'Minimum version'),
      '1.5.0',
    );
    await tester.tap(find.widgetWithText(KezinButton, 'Save versions'));
    await settle(tester);
    expect(
      find.text('The minimum version cannot be above the latest version.'),
      findsOneWidget,
    );
    verifyNever(() => repository.updateVersion(any()));
  });

  testWidgets('a version that is not three numbers is marked', (tester) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Change').first);
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(KezinTextField, 'Latest version'),
      '1.4',
    );
    await tester.tap(find.widgetWithText(KezinButton, 'Save versions'));
    await settle(tester);
    expect(
      find.text('Enter the version as three numbers, for example 1.4.0.'),
      findsOneWidget,
    );
    verifyNever(() => repository.updateVersion(any()));
  });

  testWidgets('a 403 shows the not available state', (
    tester,
  ) async {
    const forbidden = Left<Failure, Never>(
      AdminApiFailure(
        source: 'test',
        statusCode: 403,
        errorCode: 'FORBIDDEN',
        details: FailureDetails(statusCode: 403),
      ),
    );
    when(() => repository.listVersions()).thenAnswer((_) async => forbidden);
    await pump(tester);
    expect(find.byType(KezinStateView), findsOneWidget);
    expect(find.text('iOS'), findsNothing);
  });
}
