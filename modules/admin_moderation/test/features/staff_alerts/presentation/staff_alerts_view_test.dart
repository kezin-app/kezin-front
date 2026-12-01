import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/entities/staff_alert.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/usecases/get_unread_staff_alert_count_use_case.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/usecases/list_staff_alerts_use_case.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/usecases/mark_staff_alert_read_use_case.dart';
import 'package:admin_moderation/src/features/staff_alerts/presentation/blocs/staff_alert_read/staff_alert_read_bloc.dart';
import 'package:admin_moderation/src/features/staff_alerts/presentation/blocs/staff_alerts/staff_alerts_bloc.dart';
import 'package:admin_moderation/src/features/staff_alerts/presentation/blocs/staff_alerts_badge/staff_alerts_badge_bloc.dart';
import 'package:admin_moderation/src/features/staff_alerts/presentation/widgets/staff_alerts_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/staff_alert_fixtures.dart';

class _MockList extends Mock implements ListStaffAlertsUseCase {}

class _MockMark extends Mock implements MarkStaffAlertReadUseCase {}

class _MockCount extends Mock implements GetUnreadStaffAlertCountUseCase {}

const _delegates = <LocalizationsDelegate<dynamic>>[
  ...GlobalMaterialLocalizations.delegates,
  AdminModerationLocalizations.delegate,
  DesignSystemLocalizations.delegate,
  SharedLocalizations.delegate,
];

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late _MockList list;
  late _MockMark mark;
  late AdminSectionBadges badges;
  late AdminRouteRegistry registry;
  late List<AdminRouteContract> opened;

  setUpAll(() {
    registerFallbackValue(const ListStaffAlertsParams());
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    list = _MockList();
    mark = _MockMark();
    badges = AdminSectionBadges();
    registry = AdminRouteRegistry();
    opened = [];
    registry
      ..register<AdminCaseRouteContract>(opened.add)
      ..register<AdminKzUserCountRouteContract>(opened.add)
      ..register<AdminIncidentRouteContract>(opened.add);
    addTearDown(badges.dispose);
    when(() => list(any())).thenAnswer(
      (_) async => Right(
        staffAlertPage([
          staffAlert(),
          staffAlert(
            id: 'alert-2',
            type: StaffAlertType.dailyUsersThreshold,
            objectType: StaffAlertObjectType.kzUserCount,
            objectId: null,
            link: StaffAlertLink.userCount,
            age: const Duration(hours: 5),
          ),
          staffAlert(
            id: 'alert-3',
            type: StaffAlertType.incidentDeadline75,
            objectType: StaffAlertObjectType.incident,
            objectId: 'incident-1',
            link: null,
            age: const Duration(hours: 9),
          ),
          staffAlert(
            id: 'alert-4',
            type: StaffAlertType.caseOverdue,
            read: true,
            age: const Duration(days: 2),
          ),
        ], unread: 3),
      ),
    );
    when(() => mark(any())).thenAnswer(
      (invocation) async => Right(
        staffAlert(
          id: invocation.positionalArguments.first as String,
          read: true,
        ),
      ),
    );
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(2200, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final alerts = StaffAlertsBloc(list);
    addTearDown(alerts.close);
    final read = StaffAlertReadBloc(mark);
    addTearDown(read.close);
    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: _delegates,
        supportedLocales: AdminModerationLocalizations.supportedLocales,
        home: Scaffold(
          body: MultiRepositoryProvider(
            providers: [
              RepositoryProvider.value(value: badges),
              RepositoryProvider.value(value: registry),
            ],
            child: MultiBlocProvider(
              providers: [
                BlocProvider.value(value: alerts),
                BlocProvider.value(value: read),
              ],
              child: const StaffAlertsView(),
            ),
          ),
        ),
      ),
    );
    alerts.add(const StaffAlertsStartedEvent());
    await _settle(tester);
  }

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('lists the alerts with type, time and status; sets the badge', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Case at 80 % of its deadline'), findsOneWidget);
    expect(find.text('User-count warning'), findsOneWidget);
    expect(find.text('Incident at 75 % of its deadline'), findsOneWidget);
    expect(find.textContaining('Title alert-1'), findsOneWidget);
    expect(find.text('Unread'), findsWidgets);
    expect(find.text('Read'), findsOneWidget);
    expect(badges.countOf(AdminSection.moderation), 3);
  });

  testWidgets('shows a link by alert type and none where the role has none', (
    tester,
  ) async {
    await pump(tester);
    // Two case alerts (one already read) lead to their case.
    expect(find.widgetWithText(KezinButton, 'Open case'), findsNWidgets(2));
    expect(
      find.widgetWithText(KezinButton, 'Open user count'),
      findsOneWidget,
    );
    // The incident alert has no link for this role: no "Open incident".
    expect(find.widgetWithText(KezinButton, 'Open incident'), findsNothing);
    // It is unread, so it offers "Mark as read" instead.
    expect(find.widgetWithText(KezinButton, 'Mark as read'), findsOneWidget);
  });

  testWidgets('a link to a screen that is not registered is not shown', (
    tester,
  ) async {
    registry = AdminRouteRegistry()..register<AdminCaseRouteContract>((_) {});
    await pump(tester);
    expect(find.widgetWithText(KezinButton, 'Open case'), findsNWidgets(2));
    expect(find.widgetWithText(KezinButton, 'Open user count'), findsNothing);
  });

  testWidgets('opening an alert marks it read and opens its link', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Open case').first);
    await _settle(tester);
    verify(() => mark('alert-1')).called(1);
    expect(opened, [const AdminCaseRouteContract(caseId: 'case-C-1')]);
    // The list reloads after the mark.
    verify(() => list(any())).called(greaterThan(1));
  });

  testWidgets('opening the user count alert opens the counter', (tester) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Open user count'));
    await _settle(tester);
    verify(() => mark('alert-2')).called(1);
    expect(opened, [const AdminKzUserCountRouteContract()]);
  });

  testWidgets('mark as read marks without opening anything', (tester) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Mark as read'));
    await _settle(tester);
    verify(() => mark('alert-3')).called(1);
    expect(opened, isEmpty);
  });

  testWidgets('a read alert is not marked again', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Case overdue'));
    await _settle(tester);
    verifyNever(() => mark('alert-4'));
    expect(opened, [const AdminCaseRouteContract(caseId: 'case-C-1')]);
  });

  testWidgets('a gone alert shows its message and opens nothing', (
    tester,
  ) async {
    when(() => mark(any())).thenAnswer(
      (_) async => const Left(
        AdminApiFailure(
          source: 'test',
          statusCode: 404,
          errorCode: 'ADMIN_STAFF_ALERT_NOT_FOUND',
          details: FailureDetails(statusCode: 404),
        ),
      ),
    );
    await pump(tester);
    await tester.tap(find.widgetWithText(KezinButton, 'Open case').first);
    await _settle(tester);
    expect(find.text('This alert was not found.'), findsOneWidget);
    expect(opened, isEmpty);
  });

  testWidgets('no alerts shows the empty state', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => Right(staffAlertPage(const [], unread: 0)),
    );
    await pump(tester);
    expect(find.text('No alerts'), findsOneWidget);
    expect(badges.countOf(AdminSection.moderation), isNull);
  });

  testWidgets('a 403 shows the not available state', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => const Left(
        AdminApiFailure(
          source: 'test',
          statusCode: 403,
          errorCode: 'FORBIDDEN',
          details: FailureDetails(statusCode: 403),
        ),
      ),
    );
    await pump(tester);
    expect(find.byType(AdminNotAvailableState), findsOneWidget);
  });

  testWidgets('the unread filter asks for unread alerts only', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Unread (3)'));
    await _settle(tester);
    verify(
      () => list(const ListStaffAlertsParams(unreadOnly: true)),
    ).called(1);
  });

  group('StaffAlertsBadgeSync', () {
    late _MockCount count;
    var unread = 4;

    setUp(() {
      count = _MockCount();
      unread = 4;
      when(() => count(any())).thenAnswer((_) async => Right(unread));
    });

    Future<void> pumpSync(WidgetTester tester, {Object? key}) async {
      final bloc = StaffAlertsBadgeBloc(count);
      addTearDown(bloc.close);
      await tester.pumpWidget(
        RepositoryProvider.value(
          value: badges,
          child: MaterialApp(
            home: StaffAlertsBadgeSync(
              bloc: bloc,
              refreshKey: key,
              interval: const Duration(seconds: 30),
              child: const SizedBox(),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('shows the count on the moderation item at start', (
      tester,
    ) async {
      await pumpSync(tester);
      expect(badges.countOf(AdminSection.moderation), 4);
    });

    testWidgets('refreshes at the interval and on navigation', (tester) async {
      await pumpSync(tester, key: 'a');
      verify(() => count(any())).called(1);
      unread = 6;
      await tester.pump(const Duration(seconds: 31));
      expect(badges.countOf(AdminSection.moderation), 6);
      unread = 7;
      await pumpSync(tester, key: 'b');
      // A new key on a rebuilt widget: a navigation refreshes at once.
      await tester.pump();
      expect(badges.countOf(AdminSection.moderation), 7);
    });

    testWidgets('stops while the tab is hidden and resumes with a refresh', (
      tester,
    ) async {
      await pumpSync(tester);
      clearInteractions(count);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump(const Duration(seconds: 100));
      verifyNever(() => count(any()));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      verify(() => count(any())).called(1);
    });

    testWidgets('a failed refresh keeps the last count', (tester) async {
      await pumpSync(tester);
      when(() => count(any())).thenAnswer(
        (_) async => const Left(UnauthorizedFailure(source: 'test')),
      );
      await tester.pump(const Duration(seconds: 31));
      expect(badges.countOf(AdminSection.moderation), 4);
    });
  });
}
