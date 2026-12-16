import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/entities/web_push_status.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/usecases/disable_staff_web_push_use_case.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/usecases/dismiss_staff_web_push_prompt_use_case.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/usecases/enable_staff_web_push_use_case.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/usecases/set_up_staff_web_push_use_case.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/presentation/widgets/staff_web_push_notice.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';

import '../../../../helpers/web_push_fakes.dart';

class _Session implements AdminStaffSessionContract {
  @override
  AdminCurrentStaff? get currentStaff => const AdminCurrentStaff(
    userId: 'staff-1',
    email: 'm@example.test',
    displayName: 'Moderator',
    role: AdminStaffRole.moderator,
  );

  @override
  Stream<AdminCurrentStaff?> get currentStaffChanges =>
      const Stream<AdminCurrentStaff?>.empty();
}

const _delegates = <LocalizationsDelegate<dynamic>>[
  ...GlobalMaterialLocalizations.delegates,
  AdminModerationLocalizations.delegate,
  DesignSystemLocalizations.delegate,
  SharedLocalizations.delegate,
];

StaffWebPushBloc _bloc(
  FakeWebPushGateway gateway,
  FakePushTokenRepository repository,
  _Session session,
) => StaffWebPushBloc(
  SetUpStaffWebPushUseCase(gateway, repository, session),
  EnableStaffWebPushUseCase(gateway, repository, session),
  DismissStaffWebPushPromptUseCase(gateway),
  DisableStaffWebPushUseCase(gateway, repository),
);

void main() {
  late FakeWebPushGateway gateway;
  late FakePushTokenRepository repository;
  late StaffWebPushBloc bloc;
  late _Session session;

  setUp(() {
    gateway = FakeWebPushGateway();
    repository = FakePushTokenRepository();
    session = _Session();
  });

  /// A widget test whose bloc is built inside the test body, so its
  /// microtasks run in the test's zone.
  void widgetTest(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (tester) async {
        bloc = _bloc(gateway, repository, session);
        addTearDown(bloc.close);
        await body(tester);
      });

  Future<void> pumpApp(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: _delegates,
        supportedLocales: AdminModerationLocalizations.supportedLocales,
        home: Scaffold(body: home),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  group('explanation Dialog', () {
    widgetTest(
      'shows once when the browser was not asked, without asking it',
      (
        tester,
      ) async {
        await pumpApp(
          tester,
          StaffWebPushSync(bloc: bloc, child: const Text('shell')),
        );
        expect(
          find.text('Get deadline alerts in your browser'),
          findsOneWidget,
        );
        expect(
          find.textContaining('e-mail and a browser notification'),
          findsOneWidget,
        );
        expect(find.text('Allow notifications'), findsOneWidget);
        // The browser prompt opens only from the click.
        expect(gateway.requests, 0);
      },
    );

    widgetTest('Allow notifications opens the browser prompt and registers', (
      tester,
    ) async {
      await pumpApp(
        tester,
        StaffWebPushSync(bloc: bloc, child: const Text('shell')),
      );
      await tester.tap(find.text('Allow notifications'));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(gateway.requests, 1);
      expect(repository.registered, 'fcm-token-1');
      expect(find.text('Get deadline alerts in your browser'), findsNothing);
    });

    widgetTest('Not now closes it and it does not come back on sign-in', (
      tester,
    ) async {
      await pumpApp(
        tester,
        StaffWebPushSync(bloc: bloc, child: const Text('shell')),
      );
      await tester.tap(find.text('Not now'));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(gateway.requests, 0);
      expect(gateway.promptShown, isTrue);
      // The next sign-in opens a fresh shell.
      await pumpApp(tester, const SizedBox());
      await pumpApp(
        tester,
        StaffWebPushSync(bloc: bloc, child: const Text('shell')),
      );
      expect(find.text('Get deadline alerts in your browser'), findsNothing);
    });

    widgetTest('granted permission registers silently, no Dialog', (
      tester,
    ) async {
      gateway.current = WebPushPermission.granted;
      await pumpApp(
        tester,
        StaffWebPushSync(bloc: bloc, child: const Text('shell')),
      );
      expect(find.text('Get deadline alerts in your browser'), findsNothing);
      expect(repository.registered, 'fcm-token-1');
    });
  });

  group('notifications off notice on the alerts screen', () {
    Future<void> showNotice(WidgetTester tester) async {
      await pumpApp(tester, StaffWebPushNotice(bloc: bloc));
      bloc.add(const StaffWebPushStartedEvent());
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    widgetTest('denied: explains how to turn them on in the browser', (
      tester,
    ) async {
      gateway.current = WebPushPermission.denied;
      await showNotice(tester);
      expect(find.text('Browser notifications are off'), findsOneWidget);
      expect(
        find.textContaining('site settings of your browser'),
        findsOneWidget,
      );
      expect(find.text('Allow notifications'), findsNothing);
    });

    widgetTest('unsupported browser: says so and keeps the alerts', (
      tester,
    ) async {
      gateway.current = WebPushPermission.unsupported;
      await showNotice(tester);
      expect(find.text('Browser notifications are off'), findsOneWidget);
      expect(
        find.textContaining('cannot show push notifications'),
        findsOneWidget,
      );
    });

    widgetTest('closed explanation: offers Allow notifications', (
      tester,
    ) async {
      gateway.promptShown = true;
      await showNotice(tester);
      expect(find.text('Browser notifications are off'), findsOneWidget);
      await tester.tap(find.text('Allow notifications'));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(gateway.requests, 1);
      expect(find.text('Browser notifications are off'), findsNothing);
    });

    widgetTest('registered: no notice', (tester) async {
      gateway.current = WebPushPermission.granted;
      await showNotice(tester);
      expect(find.text('Browser notifications are off'), findsNothing);
    });
  });

  test('sign-out unregisters the token before it returns', () async {
    bloc = _bloc(gateway, repository, session);
    gateway.current = WebPushPermission.granted;
    bloc.add(const StaffWebPushStartedEvent());
    await bloc.stream.firstWhere((s) => s.status == WebPushStatus.registered);
    await bloc.unregisterBeforeSignOut();
    expect(repository.registered, isNull);
    expect(gateway.tokenDeleted, isTrue);
  });
}
