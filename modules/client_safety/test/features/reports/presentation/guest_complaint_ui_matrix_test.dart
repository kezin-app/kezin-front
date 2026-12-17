// The complaint channel of a guest (`/complaint`, BRQ-11 A1, A2, AC3; spec
// 111.2) on the real route, bloc, use cases and repository, with the
// guest complaint server faked.
import 'package:client_safety/client_safety.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../../support/safety_ui_support.dart';

String _path(String kind, {String? targetId}) =>
    ClientSafetyPaths.guestComplaintOf(
      kind: kind,
      targetId: targetId,
      subject: 'Kok-Zhailau hike',
    );

const _text = 'The organizer asked everybody for money at the door.';

Future<void> _fill(
  WidgetTester tester, {
  String email = 'guest@example.com',
  String category = 'Spam',
  String text = _text,
}) async {
  await enterIn(tester, KezinTextField, email);
  await tester.tap(find.text(category));
  await tester.pump();
  await enterIn(tester, KezinTextArea, text);
}

void main() {
  late ClientSafetyLocalizations l10n;
  setUp(() async => l10n = await l10nOf());

  Finder submit() => buttonLabelled(l10n.guestComplaintSubmit);
  bool enabled(WidgetTester tester) =>
      tester.widget<KezinButton>(submit()).onPressed != null;

  group(
    'who may open it (BRQ-11 A1, AC3: the guest channel needs no sign-in)',
    () {
      for (final locale in const [Locale('en'), Locale('ru')]) {
        for (final viewer in [guest, member]) {
          testWidgets('${viewer.label} in ${locale.languageCode}', (
            tester,
          ) async {
            await startEnv(tester, viewer);
            final l = await l10nOf(locale);
            await pumpSafety(
              tester,
              _path('event', targetId: 'e-1'),
              locale: locale,
              size: tallPhone,
            );
            expect(find.text(l.guestComplaintIntro), findsOneWidget);
            expect(
              find.textContaining('@'),
              findsWidgets,
              reason: 'contact e-mail',
            );
            expect(find.byType(KezinTextField), findsOneWidget);
            expect(find.byType(KezinTextArea), findsOneWidget);
            expect(find.byType(KezinRadio<String>), findsWidgets);
            // Consents are checkboxes (here: "happened offline") and there is
            // no screenshot or contact-consent control (spec 111.2 Never).
            expect(find.byType(KezinCheckbox), findsOneWidget);
            expect(find.byType(KezinSwitch), findsNothing);
            expect(find.text(l.reportFormScreenshots), findsNothing);
            expect(find.text(l.reportFormContact), findsNothing);
            expect(find.text(l.reportFormAlsoBlock), findsNothing);
            expect(find.byType(KezinDateField), findsNothing);
            expect(
              allText(tester),
              isNot(matches(forbiddenFor(locale.languageCode))),
            );
          });
        }
      }
    },
  );

  group('targets: an event or the app only (spec 111.2)', () {
    for (final kind in ['event', 'platform', 'user', 'message', 'photo']) {
      testWidgets('$kind falls back correctly', (tester) async {
        await startEnv(tester, guest);
        await pumpSafety(
          tester,
          _path(kind, targetId: kind == 'platform' ? null : 'e-1'),
          size: tallPhone,
        );
        await _fill(tester);
        await tester.tap(submit());
        await settleClient(tester);
        final filed = server.guestComplaintsFiled.single;
        if (kind == 'event') {
          expect(filed.eventId, 'e-1');
        } else {
          expect(filed.eventId, isNull, reason: 'any other target is the app');
        }
      });
    }
  });

  group('required fields (A2)', () {
    testWidgets('submit needs a valid e-mail, a category and 20-1000 chars', (
      tester,
    ) async {
      await startEnv(tester, guest);
      await pumpSafety(tester, _path('platform'), size: tallPhone);
      expect(enabled(tester), isFalse);
      await _fill(tester, email: 'not-an-email');
      expect(enabled(tester), isFalse);
      expect(find.text(l10n.guestComplaintEmailInvalid), findsOneWidget);
      await enterIn(tester, KezinTextField, 'guest@example.com');
      expect(enabled(tester), isTrue);
      await enterIn(tester, KezinTextArea, 'short');
      expect(enabled(tester), isFalse);
      expect(find.text(l10n.reportFormCommentTooShort), findsOneWidget);
      await enterIn(tester, KezinTextArea, longText('word ', 1000));
      expect(enabled(tester), isTrue);
    });

    testWidgets('a category is required', (tester) async {
      await startEnv(tester, guest);
      await pumpSafety(tester, _path('platform'), size: tallPhone);
      await enterIn(tester, KezinTextField, 'guest@example.com');
      await enterIn(tester, KezinTextArea, _text);
      expect(enabled(tester), isFalse);
    });

    testWidgets('"happened offline" asks for the date', (tester) async {
      await startEnv(tester, guest);
      await pumpSafety(tester, _path('platform'), size: tallPhone);
      await _fill(tester);
      await tester.tap(find.text(l10n.reportFormOffline));
      await tester.pump();
      expect(find.byType(KezinDateField), findsOneWidget);
      expect(enabled(tester), isFalse);
      await tester.tap(find.text(l10n.reportFormOffline));
      await tester.pump();
      expect(find.byType(KezinDateField), findsNothing);
      expect(enabled(tester), isTrue);
    });
  });

  group('sending', () {
    testWidgets('the acknowledgment has the case number, the deadline and '
        'says the reply comes by e-mail (R2, R3, AC3)', (tester) async {
      await startEnv(tester, guest);
      await pumpSafety(
        tester,
        _path('event', targetId: 'e-1'),
        size: tallPhone,
      );
      await _fill(tester);
      await tester.tap(submit());
      await settleClient(tester);
      expect(find.byType(KezinTextArea), findsNothing);
      expect(find.text(l10n.guestComplaintSentTitle), findsOneWidget);
      expect(
        find.text(l10n.guestComplaintSentBody('guest@example.com')),
        findsOneWidget,
      );
      expect(find.textContaining('KZ-2026-'), findsOneWidget);
      final sent = server.guestComplaintsFiled.single;
      expect(sent.email, 'guest@example.com');
      expect(sent.happenedOffline, isFalse);
    });

    testWidgets('no network: a snackbar, the form and the text are kept', (
      tester,
    ) async {
      await startEnv(tester, guest);
      await pumpSafety(tester, _path('platform'), size: tallPhone);
      await _fill(tester);
      FakeCallControl.instance.failNextOffline(
        FakeGuestComplaintsRemoteDataSource.submitOp,
      );
      await tester.tap(submit());
      await settleClient(tester);
      expect(find.text(l10n.guestComplaintOffline), findsOneWidget);
      expect(find.byType(KezinTextArea), findsOneWidget);
      expect(server.guestComplaintsFiled, isEmpty);
      expect(enabled(tester), isTrue);
    });

    testWidgets('a rate limit shows the generic error and keeps the form', (
      tester,
    ) async {
      await startEnv(tester, guest);
      await pumpSafety(tester, _path('platform'), size: tallPhone);
      await _fill(tester);
      FakeCallControl.instance.failNext(
        FakeGuestComplaintsRemoteDataSource.submitOp,
        statusCode: 429,
        errorCode: 'RATE_LIMITED',
      );
      await tester.tap(submit());
      await settleClient(tester);
      expect(find.text(l10n.reportFormErrorGeneric), findsOneWidget);
      expect(find.byType(KezinTextArea), findsOneWidget);
    });
  });

  group('loading shows on Send complaint alone', () {
    testWidgets('success', (tester) async {
      await startEnv(tester, guest);
      await pumpSafety(tester, _path('platform'), size: tallPhone);
      await _fill(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: submit(),
        operation: FakeGuestComplaintsRemoteDataSource.submitOp,
      );
      expect(find.text(l10n.guestComplaintSentTitle), findsOneWidget);
    });

    testWidgets('failure', (tester) async {
      await startEnv(tester, guest);
      await pumpSafety(tester, _path('platform'), size: tallPhone);
      await _fill(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: submit(),
        operation: FakeGuestComplaintsRemoteDataSource.submitOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.byType(KezinTextArea), findsOneWidget);
    });
  });

  group('screen states', () {
    testWidgets('offline categories, Retry loads on its button', (
      tester,
    ) async {
      await startEnv(tester, guest);
      FakeCallControl.instance.failNextOffline(
        FakeGuestComplaintsRemoteDataSource.categoriesOp,
      );
      await pumpSafety(tester, _path('platform'));
      expect(find.text(l10n.reportFormOfflineTitle), findsOneWidget);
      expect(find.byType(KezinTextArea), findsNothing);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.reportFormRetry),
        operation: FakeGuestComplaintsRemoteDataSource.categoriesOp,
      );
      expect(find.byType(KezinTextArea), findsOneWidget);
    });

    testWidgets('a failed retry keeps the error', (tester) async {
      await startEnv(tester, guest);
      FakeCallControl.instance.failNext(
        FakeGuestComplaintsRemoteDataSource.categoriesOp,
      );
      await pumpSafety(tester, _path('platform'));
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.reportFormRetry),
        operation: FakeGuestComplaintsRemoteDataSource.categoriesOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text(l10n.reportFormErrorTitle), findsOneWidget);
    });
  });

  group('layout', () {
    testClientLayouts('guest complaint', (tester, layout) async {
      await startEnv(tester, guest);
      await layout.pump(
        tester,
        routes: clientSafetyRoutes,
        path: _path('event', targetId: 'e-1'),
      );
      expect(find.byType(KezinTextArea), findsOneWidget);
    });
  });
}
