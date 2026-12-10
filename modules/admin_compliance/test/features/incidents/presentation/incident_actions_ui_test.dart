import 'package:admin_api/admin_api.dart';
import 'package:admin_compliance/admin_compliance.dart';
import 'package:admin_compliance/src/features/incidents/data/datasources/incident_remote_data_source.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:admin_test_support/src/admin_compliance/features/incidents/data/datasources/fake_incident_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/compliance_ui.dart';

const _recordStep = FakeIncidentRemoteDataSource.recordStepOp;
const _authorityNotice = FakeIncidentRemoteDataSource.authorityNoticeOp;
const _notifyUsers = FakeIncidentRemoteDataSource.notifyUsersOp;
const _close = FakeIncidentRemoteDataSource.closeOp;

typedef _Kind = AdminIncidentChecklistItemKind;

/// Seeds an incident and returns the path that opens it.
String Function(AdminFakeEnvironment) _incident({
  required AdminIncidentStatus status,
  AdminIncidentClassification classification =
      AdminIncidentClassification.undetermined,
  Set<_Kind> done = const {},
}) => (environment) {
  final fake = sl<IncidentRemoteDataSource>() as FakeIncidentRemoteDataSource;
  final id = fake.seedIncident(
    status: status,
    classification: classification,
    done: done,
  );
  return '/home/compliance/incidents/$id';
};

final _fresh = _incident(status: AdminIncidentStatus.open);
final _assessable = _incident(
  status: AdminIncidentStatus.contained,
  done: {_Kind.contain},
);
final _authorityDone = _incident(
  status: AdminIncidentStatus.authorityNotified,
  classification: AdminIncidentClassification.personalDataBreach,
  done: {_Kind.contain, _Kind.assess, _Kind.notifyAuthority},
);
final _remediated = _incident(
  status: AdminIncidentStatus.remediated,
  classification: AdminIncidentClassification.personalDataBreach,
  done: {
    _Kind.contain,
    _Kind.assess,
    _Kind.notifyAuthority,
    _Kind.notifyUsers,
    _Kind.remediate,
  },
);
final _notBreach = _incident(
  status: AdminIncidentStatus.contained,
  classification: AdminIncidentClassification.notPersonalDataBreach,
  done: {_Kind.contain, _Kind.assess},
);

Future<AdminComplianceLocalizations> _open(
  WidgetTester tester,
  String Function(AdminFakeEnvironment) path, {
  AdminStaffRole role = AdminStaffRole.admin,
  Locale locale = const Locale('en'),
}) async {
  await pumpComplianceScreen(
    tester,
    role: role,
    pathFor: path,
    locale: locale,
  );
  return textsOf(locale);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settleAdmin(tester);
}

Future<void> _type(WidgetTester tester, Finder field, String text) async {
  await tester.enterText(field, text);
  await tester.pump();
}

void main() {
  group('record a step', () {
    testWidgets('loads on the dialog button, then marks the step done', (
      tester,
    ) async {
      final l10n = await _open(tester, _fresh);
      expect(pageButton(l10n.incidentStepRecord), findsNWidgets(5));
      await _tap(tester, pageButton(l10n.incidentStepRecord).first);

      await expectActionLoadsOnItsButton(
        tester,
        button: dialogButton(l10n.incidentStepSubmit),
        operation: _recordStep,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text(l10n.incidentStepErrorTitle), findsOneWidget);
      await expectActionLoadsOnItsButton(
        tester,
        button: dialogButton(l10n.incidentStepSubmit),
        operation: _recordStep,
      );

      expect(
        pageButton(l10n.incidentStepRecord),
        findsNWidgets(4),
        reason: 'the contained step is done, so it offers no button',
      );
      expect(find.text(l10n.incidentLogEmpty), findsNothing);
    });

    testWidgets('assess asks for the assessment and cancel changes nothing', (
      tester,
    ) async {
      final l10n = await _open(
        tester,
        _assessable,
        locale: const Locale('ru'),
      );
      await _tap(tester, pageButton(l10n.incidentStepRecord).first);

      await tester.tap(dialogButton(l10n.incidentStepSubmit));
      await settleAdmin(tester);
      expect(find.text(l10n.incidentStepErrorClassification), findsOneWidget);
      expect(FakeCallControl.instance.calls(_recordStep), 0);

      await tester.tap(dialogButton(l10n.incidentStepCancel));
      await settleAdmin(tester);
      expect(find.byWidgetPredicate((w) => w is KezinDialog), findsNothing);
      expect(FakeCallControl.instance.calls(_recordStep), 0);
    });

    testWidgets('assess loads once an assessment is chosen', (tester) async {
      final l10n = await _open(tester, _assessable);
      await _tap(tester, pageButton(l10n.incidentStepRecord).first);
      await tester.tap(
        find.text(l10n.incidentClassificationPersonalDataBreach),
      );
      await tester.pump();

      await expectActionLoadsOnItsButton(
        tester,
        button: dialogButton(l10n.incidentStepSubmit),
        operation: _recordStep,
      );
      expect(
        find.text(l10n.incidentClassificationPersonalDataBreach),
        findsWidgets,
      );
    });

    testWidgets('a step out of order shows the server message in the dialog', (
      tester,
    ) async {
      final l10n = await _open(tester, _fresh);
      // The second open step is "assess", which needs "contain" first.
      await _tap(tester, pageButton(l10n.incidentStepRecord).at(1));
      await tester.tap(
        find.text(l10n.incidentClassificationPersonalDataBreach),
      );
      await tester.pump();
      await tester.tap(dialogButton(l10n.incidentStepSubmit));
      await settleAdmin(tester);

      expect(find.text(l10n.incidentErrorStepOrder), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is KezinDialog), findsOneWidget);
    });
  });

  group('add a note', () {
    testWidgets('needs text, loads on its button and never edits', (
      tester,
    ) async {
      final l10n = await _open(tester, _fresh);
      await _tap(tester, pageButton(l10n.incidentLogAddNote));

      await tester.tap(dialogButton(l10n.incidentStepSubmit));
      await settleAdmin(tester);
      expect(find.text(l10n.incidentStepErrorNote), findsOneWidget);
      expect(FakeCallControl.instance.calls(_recordStep), 0);

      await _type(
        tester,
        find.widgetWithText(KezinTextArea, l10n.incidentStepNote),
        'The key was found in a public repository.',
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: dialogButton(l10n.incidentStepSubmit),
        operation: _recordStep,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: dialogButton(l10n.incidentStepSubmit),
        operation: _recordStep,
      );
      expect(find.text(l10n.incidentLogEmpty), findsNothing);
      expect(
        pageButton(l10n.incidentStepRecord),
        findsNWidgets(5),
        reason: 'a note changes no checklist step',
      );
    });
  });

  group('authority notice', () {
    testWidgets('opens the prefilled notice, read-only, with a copy action', (
      tester,
    ) async {
      final l10n = await _open(
        tester,
        _authorityDone,
        locale: const Locale('kk'),
      );
      await _tap(tester, pageButton(l10n.incidentAuthorityNoticeButton));

      expect(FakeCallControl.instance.calls(_authorityNotice), 1);
      expect(find.text(l10n.incidentAuthorityNoticeTitle), findsOneWidget);
      expect(find.text(l10n.incidentAuthorityNoticeRu), findsOneWidget);
      expect(find.text(l10n.incidentAuthorityNoticeKk), findsOneWidget);
      expect(
        pageButton(l10n.incidentAuthorityNoticeCopy),
        findsNWidgets(2),
        reason: 'one copy action per language',
      );
      expect(find.byType(KezinTextField), findsNothing);
      expect(find.byType(KezinTextArea), findsNothing);

      await tester.tap(pageButton(l10n.incidentAuthorityNoticeCopy).first);
      await settleAdmin(tester);
      expect(find.text(l10n.incidentAuthorityNoticeCopied), findsOneWidget);

      // The snackbar covers the dialog's footer until it times out.
      await tester.pump(const Duration(seconds: 8));
      await settleAdmin(tester);
      await tester.tap(dialogButton(l10n.complianceClose));
      await settleAdmin(tester);
      expect(find.byWidgetPredicate((w) => w is KezinDialog), findsNothing);
    });

    testWidgets('a failed load shows the error in the dialog', (tester) async {
      final l10n = await _open(tester, _authorityDone);
      FakeCallControl.instance.failNext(_authorityNotice);
      await _tap(tester, pageButton(l10n.incidentAuthorityNoticeButton));

      expect(find.text(l10n.complianceErrorTitle), findsWidgets);
      expect(find.text(l10n.incidentAuthorityNoticeCopy), findsNothing);
    });
  });

  group('notify users', () {
    Future<void> fill(
      WidgetTester tester,
      AdminComplianceLocalizations l10n,
    ) async {
      await _type(
        tester,
        find.widgetWithText(KezinTextArea, l10n.incidentNotifyTextRu),
        'Мы обнаружили инцидент безопасности данных.',
      );
      await _type(
        tester,
        find.widgetWithText(KezinTextArea, l10n.incidentNotifyTextKk),
        'Біз деректер инцидентін анықтадық.',
      );
      await _type(
        tester,
        find.widgetWithText(KezinTextArea, l10n.incidentNotifyTextEn),
        'We found a data incident.',
      );
    }

    testWidgets('needs all three texts before any request', (tester) async {
      final l10n = await _open(tester, _authorityDone);
      await _tap(tester, pageButton(l10n.incidentNotifyButton));

      await tester.tap(dialogButton(l10n.incidentNotifyReview));
      await settleAdmin(tester);

      expect(find.text(l10n.incidentNotifyTextError), findsNWidgets(3));
      expect(find.text(l10n.incidentNotifyConfirmTitle), findsNothing);
      expect(FakeCallControl.instance.calls(_notifyUsers), 0);
    });

    testWidgets('asks to confirm, and Back changes nothing', (tester) async {
      final l10n = await _open(tester, _authorityDone);
      await _tap(tester, pageButton(l10n.incidentNotifyButton));
      await fill(tester, l10n);

      await tester.tap(dialogButton(l10n.incidentNotifyReview));
      await settleAdmin(tester);
      expect(find.text(l10n.incidentNotifyConfirmTitle), findsOneWidget);

      await tester.tap(dialogButton(l10n.incidentNotifyBack));
      await settleAdmin(tester);
      expect(find.text(l10n.incidentNotifyConfirmTitle), findsNothing);
      expect(FakeCallControl.instance.calls(_notifyUsers), 0);
      expect(find.text(l10n.incidentNotifyTitle), findsWidgets);
    });

    testWidgets('sending loads on the review button, then lists the notice', (
      tester,
    ) async {
      final l10n = await _open(tester, _authorityDone);
      await _tap(tester, pageButton(l10n.incidentNotifyButton));
      await fill(tester, l10n);
      final calls = FakeCallControl.instance..hold(_notifyUsers);

      await tester.tap(dialogButton(l10n.incidentNotifyReview));
      await settleAdmin(tester);
      await tester.tap(dialogButton(l10n.incidentNotifySend));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(calls.calls(_notifyUsers), 1);
      expect(
        isLoadingAction(tester.widget(dialogButton(l10n.incidentNotifyReview))),
        isTrue,
        reason: 'the sending shows as the loading state of the button',
      );
      expect(findLoadingActions(), findsOneWidget);

      calls.release(_notifyUsers);
      await settleAdmin(tester);
      expect(find.byWidgetPredicate((w) => w is KezinDialog), findsNothing);
      expect(
        pageButton(l10n.incidentNotifyButton),
        findsNothing,
        reason: 'the step is recorded by sending',
      );
      expect(find.text(l10n.incidentNoticesEmpty), findsNothing);
    });

    testWidgets('a failed send shows the message and keeps the dialog', (
      tester,
    ) async {
      final l10n = await _open(tester, _authorityDone);
      await _tap(tester, pageButton(l10n.incidentNotifyButton));
      await fill(tester, l10n);
      FakeCallControl.instance.failNext(_notifyUsers);

      await tester.tap(dialogButton(l10n.incidentNotifyReview));
      await settleAdmin(tester);
      await tester.tap(dialogButton(l10n.incidentNotifySend));
      await settleAdmin(tester);

      expect(find.text(l10n.incidentStepErrorTitle), findsOneWidget);
      expect(findLoadingActions(), findsNothing);
      expect(pageButton(l10n.incidentNotifyButton), findsOneWidget);
    });

    testWidgets('listed users need valid ids', (tester) async {
      final l10n = await _open(tester, _authorityDone);
      await _tap(tester, pageButton(l10n.incidentNotifyButton));
      await tester.tap(find.text(l10n.incidentNotifyAudienceListed));
      await tester.pump();
      await fill(tester, l10n);
      await _type(
        tester,
        find.widgetWithText(KezinTextArea, l10n.incidentNotifyUserIds),
        'not-an-id',
      );

      await tester.tap(dialogButton(l10n.incidentNotifyReview));
      await settleAdmin(tester);

      expect(find.text(l10n.incidentNotifyUserIdsError), findsOneWidget);
      expect(FakeCallControl.instance.calls(_notifyUsers), 0);
    });
  });

  group('close an incident', () {
    Future<void> fill(
      WidgetTester tester,
      AdminComplianceLocalizations l10n,
    ) async {
      await _type(
        tester,
        find.widgetWithText(KezinTextArea, l10n.incidentCloseRootCause),
        'A leaked access key.',
      );
      await _type(
        tester,
        find.widgetWithText(KezinTextArea, l10n.incidentCloseFix),
        'The key was rotated.',
      );
    }

    testWidgets('loads on the dialog button, then the record is read-only', (
      tester,
    ) async {
      final l10n = await _open(tester, _remediated);
      await _tap(tester, pageButton(l10n.incidentCloseButton));
      expect(find.text(l10n.incidentCloseJustification), findsNothing);
      await fill(tester, l10n);

      await expectActionLoadsOnItsButton(
        tester,
        button: dialogButton(l10n.incidentCloseSubmit),
        operation: _close,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text(l10n.incidentCloseErrorTitle), findsOneWidget);
      await expectActionLoadsOnItsButton(
        tester,
        button: dialogButton(l10n.incidentCloseSubmit),
        operation: _close,
      );

      expect(find.text(l10n.incidentClosedSection), findsOneWidget);
      for (final gone in [
        l10n.incidentCloseButton,
        l10n.incidentStepRecord,
        l10n.incidentNotifyButton,
        l10n.incidentLogAddNote,
        l10n.incidentAuthorityNoticeButton,
      ]) {
        expect(pageButton(gone), findsNothing, reason: gone);
      }
    });

    testWidgets('needs a root cause and a fix; cancel changes nothing', (
      tester,
    ) async {
      final l10n = await _open(tester, _remediated, locale: const Locale('ru'));
      await _tap(tester, pageButton(l10n.incidentCloseButton));

      await tester.tap(dialogButton(l10n.incidentCloseSubmit));
      await settleAdmin(tester);
      expect(find.text(l10n.incidentCloseTextError), findsNWidgets(2));
      expect(FakeCallControl.instance.calls(_close), 0);

      await tester.tap(dialogButton(l10n.incidentCloseCancel));
      await settleAdmin(tester);
      expect(find.byWidgetPredicate((w) => w is KezinDialog), findsNothing);
      expect(FakeCallControl.instance.calls(_close), 0);
      expect(pageButton(l10n.incidentCloseButton), findsOneWidget);
    });

    testWidgets('a non-breach is closed with its justification', (
      tester,
    ) async {
      final l10n = await _open(tester, _notBreach);
      await _tap(tester, pageButton(l10n.incidentCloseButton));
      expect(find.text(l10n.incidentCloseNotBreachNote), findsOneWidget);
      await fill(tester, l10n);

      await tester.tap(dialogButton(l10n.incidentCloseSubmit));
      await settleAdmin(tester);
      expect(
        find.text(l10n.incidentCloseTextError),
        findsOneWidget,
        reason: 'the justification is required',
      );
      expect(FakeCallControl.instance.calls(_close), 0);

      await _type(
        tester,
        find.widgetWithText(KezinTextArea, l10n.incidentCloseJustification),
        'No personal data was reachable.',
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: dialogButton(l10n.incidentCloseSubmit),
        operation: _close,
      );
      expect(find.text(l10n.incidentFactJustification), findsOneWidget);
    });

    testWidgets('closing an unassessed incident names the missing steps', (
      tester,
    ) async {
      final l10n = await _open(tester, _fresh);
      await _tap(tester, pageButton(l10n.incidentCloseButton));
      await fill(tester, l10n);

      await tester.tap(dialogButton(l10n.incidentCloseSubmit));
      await settleAdmin(tester);

      expect(
        find.textContaining(l10n.incidentStepKindAssess),
        findsWidgets,
        reason: 'the dialog lists the step the close rule needs',
      );
      expect(find.byWidgetPredicate((w) => w is KezinDialog), findsOneWidget);
      expect(find.text(l10n.incidentClosedSection), findsNothing);
    });
  });
}
