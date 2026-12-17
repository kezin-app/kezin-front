import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/close_incident_use_case.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/get_authority_notice_use_case.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/get_incident_use_case.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/notify_incident_users_use_case.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/record_incident_step_use_case.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/authority_notice/authority_notice_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/close_incident/close_incident_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident/incident_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/notify_users/notify_users_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/record_step/record_step_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/widgets/incident_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/incident_fixtures.dart';
import '../../../helpers/log_fixtures.dart';
import '../../../helpers/pump_compliance.dart';

class _MockGet extends Mock implements GetIncidentUseCase {}

class _MockRecord extends Mock implements RecordIncidentStepUseCase {}

class _MockNotice extends Mock implements GetAuthorityNoticeUseCase {}

class _MockNotify extends Mock implements NotifyIncidentUsersUseCase {}

class _MockClose extends Mock implements CloseIncidentUseCase {}

AdminApiFailure _failure(String code, [int status = 409]) => AdminApiFailure(
  source: 'test',
  statusCode: status,
  errorCode: code,
  details: FailureDetails(statusCode: status),
);

void main() {
  late _MockGet get;
  late _MockRecord record;
  late _MockNotice notice;
  late _MockNotify notify;
  late _MockClose close;

  setUpAll(() {
    registerFallbackValue(
      const CloseIncidentParams(
        incidentId: 'id',
        classification: IncidentClassification.personalDataBreach,
        request: CloseIncidentRequest(rootCause: 'abcde', fix: 'abcde'),
      ),
    );
    registerFallbackValue(
      RecordIncidentStepParams(
        incidentId: 'id',
        request: RecordStepRequest(
          kind: IncidentStepKind.contain,
          doneAt: fixtureNow,
        ),
      ),
    );
    registerFallbackValue(
      const NotifyIncidentUsersParams(
        incidentId: 'id',
        request: NotifyUsersRequest(
          audience: IncidentNoticeAudience.allActiveUsers,
          textRu: 'ru',
          textKk: 'kk',
          textEn: 'en',
        ),
      ),
    );
  });

  setUp(() {
    get = _MockGet();
    record = _MockRecord();
    notice = _MockNotice();
    notify = _MockNotify();
    close = _MockClose();
    when(() => notice(any())).thenAnswer(
      (_) async => Right(
        AuthorityNotice(
          incidentId: 'id',
          operatorName: '[FOUNDER FULL NAME]',
          operatorContact: 'privacy@example.test',
          ru: 'Уведомление об инциденте',
          kk: 'Инцидент туралы хабарландыру',
          generatedAt: fixtureNow,
        ),
      ),
    );
    sl
      ..registerFactory<RecordStepBloc>(() => RecordStepBloc(record))
      ..registerFactory<NotifyUsersBloc>(() => NotifyUsersBloc(notify))
      ..registerFactory<CloseIncidentBloc>(() => CloseIncidentBloc(close))
      ..registerFactory<AuthorityNoticeBloc>(() => AuthorityNoticeBloc(notice));
  });

  tearDown(() async {
    await sl.reset();
  });

  Future<void> pump(WidgetTester tester, Incident value) async {
    when(() => get(any())).thenAnswer((_) async => Right(value));
    final bloc = IncidentBloc(get);
    addTearDown(bloc.close);
    await pumpCompliance(
      tester,
      BlocProvider.value(value: bloc, child: const IncidentView()),
    );
    bloc.add(IncidentStartedEvent(value.incidentId));
    await settle(tester);
  }

  Finder button(String label) => find.widgetWithText(KezinButton, label);

  Finder field(Type type, String label) => find.descendant(
    of: find.widgetWithText(
      type == KezinTextArea ? KezinTextArea : KezinTextField,
      label,
    ),
    matching: find.byType(EditableText),
  );

  RecordStepRequest sentStep() =>
      (verify(() => record(captureAny())).captured.last
              as RecordIncidentStepParams)
          .request;

  group('checklist and step log', () {
    testWidgets('shows the six steps in order with the time of a done one', (
      tester,
    ) async {
      await pump(
        tester,
        incident(
          checklist: checklist(done: 1),
          steps: [step(note: 'Closed the bucket', evidence: 'TICKET-1')],
        ),
      );
      expect(find.text('Checklist'), findsOneWidget);
      final labels = [
        'Contain the incident',
        'Assess the data affected',
        'Notify the authorized body',
        'Notify affected users',
        'Remediate',
        'Document',
      ];
      double? previous;
      for (final label in labels) {
        final top = tester.getTopLeft(find.text(label).first).dy;
        if (previous != null) expect(top, greaterThan(previous), reason: label);
        previous = top;
      }
      expect(find.textContaining('Done '), findsWidgets);
      // The log shows the entry with who, evidence and note.
      expect(find.text('Step log'), findsOneWidget);
      expect(find.textContaining('Contain the incident, '), findsWidgets);
      expect(find.text('Evidence: TICKET-1'), findsOneWidget);
      expect(find.text('Closed the bucket'), findsOneWidget);
      expect(button('Record step'), findsNWidgets(4));
      expect(button('Notify users'), findsOneWidget);
      expect(button('Authority notice'), findsOneWidget);
    });

    testWidgets('the work screen meets the WCAG 2.2 AA guidelines', (
      tester,
    ) async {
      await pump(
        tester,
        incident(
          checklist: checklist(done: 1),
          steps: [step(note: 'Closed the bucket', evidence: 'TICKET-1')],
        ),
      );
      await expectMeetsWcagAa(tester);
    });

    testWidgets('the log has no edit or delete, only add note', (tester) async {
      await pump(
        tester,
        incident(checklist: checklist(done: 1), steps: [step()]),
      );
      for (final label in ['Edit', 'Delete', 'Remove', 'Reopen']) {
        expect(button(label), findsNothing, reason: label);
      }
      expect(button('Add note'), findsOneWidget);
    });

    testWidgets('a closed incident offers no step, note or notice', (
      tester,
    ) async {
      await pump(
        tester,
        incident(
          summary: incidentSummary(status: IncidentStatus.closed),
          checklist: checklist(done: 6),
          steps: [step()],
        ),
      );
      expect(button('Record step'), findsNothing);
      expect(button('Add note'), findsNothing);
      // The log does not suggest a note that cannot be added any more.
      expect(find.text('Every entry is kept as recorded.'), findsOneWidget);
      expect(find.textContaining('Add a note'), findsNothing);
      expect(button('Notify users'), findsNothing);
      expect(button('Authority notice'), findsNothing);
    });

    testWidgets('recording a step sends its time and evidence and updates', (
      tester,
    ) async {
      final updated = incident(
        summary: incidentSummary(status: IncidentStatus.contained),
        checklist: checklist(done: 1),
        steps: [step(evidence: 'TICKET-9')],
      );
      when(() => record(any())).thenAnswer((_) async => Right(updated));
      await pump(tester, incident(checklist: checklist()));
      await tester.tap(button('Record step').first);
      await settle(tester);
      expect(find.text('Record: Contain the incident'), findsOneWidget);
      await tester.enterText(
        field(KezinTextField, 'Evidence reference'),
        'TICKET-9',
      );
      await tester.tap(button('Save entry'));
      await settle(tester);
      final sent = sentStep();
      expect(sent.kind, IncidentStepKind.contain);
      expect(sent.evidenceRef, 'TICKET-9');
      expect(sent.classification, isNull);
      expect(find.text('Evidence: TICKET-9'), findsOneWidget);
      expect(find.text('Contained'), findsWidgets);
    });

    testWidgets('assess asks for the classification before any request', (
      tester,
    ) async {
      when(() => record(any())).thenAnswer(
        (_) async => Right(incident(checklist: checklist(done: 2))),
      );
      await pump(tester, incident(checklist: checklist(done: 1)));
      await tester.tap(button('Record step').first);
      await settle(tester);
      expect(find.text('Record: Assess the data affected'), findsOneWidget);
      await tester.tap(button('Save entry'));
      await settle(tester);
      expect(find.text('Choose the assessment.'), findsOneWidget);
      verifyNever(() => record(any()));
      await tester.tap(find.text('Not a personal-data breach'));
      await tester.pump();
      await tester.tap(button('Save entry'));
      await settle(tester);
      expect(
        sentStep().classification,
        IncidentClassification.notPersonalDataBreach,
      );
    });

    testWidgets('the server errors of a step show their messages', (
      tester,
    ) async {
      final cases = {
        'INCIDENT_STEP_ORDER_INVALID':
            'Earlier steps are not done yet, or this step is already recorded.',
        'INCIDENT_CLASSIFICATION_REQUIRED':
            'Choose whether personal data was affected.',
        'INCIDENT_CLOSED': 'This incident is closed and cannot be changed.',
      };
      for (final entry in cases.entries) {
        when(
          () => record(any()),
        ).thenAnswer((_) async => Left(_failure(entry.key)));
        await pump(tester, incident(checklist: checklist()));
        await tester.tap(button('Record step').first);
        await settle(tester);
        await tester.tap(button('Save entry'));
        await settle(tester);
        expect(find.text(entry.value), findsOneWidget, reason: entry.key);
        // The dialog stays open.
        expect(find.text('Record: Contain the incident'), findsOneWidget);
        await tester.tap(button('Cancel'));
        await settle(tester);
      }
    });

    testWidgets('a note needs a text and is appended', (tester) async {
      final updated = incident(
        checklist: checklist(done: 1),
        steps: [
          step(),
          step(
            id: 'step-2',
            kind: IncidentStepKind.note,
            note: 'Correction of the time',
          ),
        ],
      );
      when(() => record(any())).thenAnswer((_) async => Right(updated));
      await pump(
        tester,
        incident(checklist: checklist(done: 1), steps: [step()]),
      );
      await tester.tap(button('Add note'));
      await settle(tester);
      await tester.tap(button('Save entry'));
      await settle(tester);
      expect(find.text('Enter a note, up to 4000 characters.'), findsOneWidget);
      verifyNever(() => record(any()));
      await tester.enterText(
        field(KezinTextArea, 'Note'),
        'Correction of the time',
      );
      await tester.tap(button('Save entry'));
      await settle(tester);
      final sent = sentStep();
      expect(sent.kind, IncidentStepKind.note);
      expect(sent.note, 'Correction of the time');
      expect(find.text('Correction of the time'), findsOneWidget);
      // The earlier entry is still there, unchanged.
      expect(find.textContaining('Contain the incident, '), findsWidgets);
    });
  });

  group('authority notice', () {
    testWidgets('shows the Russian and Kazakh text with a copy action', (
      tester,
    ) async {
      await pump(tester, incident(checklist: checklist(done: 2)));
      await tester.tap(button('Authority notice'));
      await settle(tester);
      expect(find.text('Notice to the authorized body'), findsOneWidget);
      expect(find.text('Уведомление об инциденте'), findsOneWidget);
      expect(find.text('Инцидент туралы хабарландыру'), findsOneWidget);
      expect(button('Copy'), findsNWidgets(2));
      await tester.tap(button('Copy').first);
      await settle(tester);
      expect(find.text('Copied'), findsOneWidget);
    });

    testWidgets('a failure shows its message', (tester) async {
      when(
        () => notice(any()),
      ).thenAnswer((_) async => Left(_failure('INCIDENT_NOT_FOUND', 404)));
      await pump(tester, incident(checklist: checklist(done: 2)));
      await tester.tap(button('Authority notice'));
      await settle(tester);
      expect(find.text('This incident no longer exists.'), findsOneWidget);
    });
  });

  group('notify users', () {
    final ready = incident(checklist: checklist(done: 3));

    Future<void> fillTexts(WidgetTester tester) async {
      await tester.enterText(
        field(KezinTextArea, 'Notice text, Russian'),
        'Текст',
      );
      await tester.enterText(
        field(KezinTextArea, 'Notice text, Kazakh'),
        'Мәтін',
      );
      await tester.enterText(
        field(KezinTextArea, 'Notice text, English'),
        'Text',
      );
    }

    testWidgets('refuses missing texts before the confirmation', (
      tester,
    ) async {
      await pump(tester, ready);
      await tester.tap(button('Notify users').first);
      await settle(tester);
      await tester.tap(button('Review and send'));
      await settle(tester);
      expect(find.text('Enter 1 to 1000 characters.'), findsNWidgets(3));
      expect(find.text('Send the notice?'), findsNothing);
      verifyNever(() => notify(any()));
    });

    testWidgets('a listed audience needs valid user ids', (tester) async {
      await pump(tester, ready);
      await tester.tap(button('Notify users').first);
      await settle(tester);
      await tester.tap(find.text('Listed users'));
      await tester.pump();
      await fillTexts(tester);
      await tester.tap(button('Review and send'));
      await settle(tester);
      expect(
        find.text('Enter at least one valid user ID (UUID).'),
        findsOneWidget,
      );
      verifyNever(() => notify(any()));
    });

    testWidgets('asks for a confirmation, then sends and updates', (
      tester,
    ) async {
      final sentNotice = IncidentUserNotice(
        noticeId: 'notice-1',
        audience: IncidentNoticeAudience.allActiveUsers,
        recipientsCount: 1240,
        channels: const [
          IncidentNoticeChannel.inApp,
          IncidentNoticeChannel.push,
          IncidentNoticeChannel.sms,
        ],
        sentAt: fixtureNow,
        sentBy: registrar,
      );
      when(() => notify(any())).thenAnswer(
        (_) async => Right(
          incident(
            summary: incidentSummary(status: IncidentStatus.usersNotified),
            checklist: checklist(done: 4),
            userNotices: [sentNotice],
          ),
        ),
      );
      await pump(tester, ready);
      expect(
        find.text('No notice has been sent to users yet.'),
        findsOneWidget,
      );
      await tester.tap(button('Notify users').first);
      await settle(tester);
      await fillTexts(tester);
      await tester.tap(find.text('Also send by SMS'));
      await tester.pump();
      await tester.tap(button('Review and send'));
      await settle(tester);
      expect(find.text('Send the notice?'), findsOneWidget);
      expect(find.textContaining('all active users'), findsWidgets);
      expect(find.textContaining('in-app, push and SMS'), findsOneWidget);
      verifyNever(() => notify(any()));
      await tester.tap(button('Send'));
      await settle(tester);
      final params =
          verify(() => notify(captureAny())).captured.single
              as NotifyIncidentUsersParams;
      expect(params.request.sms, isTrue);
      expect(params.request.textKk, 'Мәтін');
      expect(params.request.audience, IncidentNoticeAudience.allActiveUsers);
      expect(find.textContaining('1240 recipients'), findsOneWidget);
      expect(find.text('Users notified'), findsWidgets);
    });

    testWidgets('going back from the confirmation sends nothing', (
      tester,
    ) async {
      await pump(tester, ready);
      await tester.tap(button('Notify users').first);
      await settle(tester);
      await fillTexts(tester);
      await tester.tap(button('Review and send'));
      await settle(tester);
      await tester.tap(button('Back').last);
      await settle(tester);
      verifyNever(() => notify(any()));
      expect(find.text('Notify users'), findsWidgets);
    });

    testWidgets('a missing text from the server shows its message', (
      tester,
    ) async {
      when(() => notify(any())).thenAnswer(
        (_) async => Left(_failure('INCIDENT_NOTICE_TEXT_MISSING', 422)),
      );
      await pump(tester, ready);
      await tester.tap(button('Notify users').first);
      await settle(tester);
      await fillTexts(tester);
      await tester.tap(button('Review and send'));
      await settle(tester);
      await tester.tap(button('Send'));
      await settle(tester);
      expect(
        find.text('Enter the notice text in all three languages.'),
        findsOneWidget,
      );
    });
  });

  group('close', () {
    final breach = incidentSummary(
      status: IncidentStatus.remediated,
      classification: IncidentClassification.personalDataBreach,
    );
    final notBreach = incidentSummary(
      status: IncidentStatus.contained,
      classification: IncidentClassification.notPersonalDataBreach,
    );

    CloseIncidentParams closeParams() =>
        verify(() => close(captureAny())).captured.single
            as CloseIncidentParams;

    testWidgets('the close dialog meets the WCAG 2.2 AA guidelines', (
      tester,
    ) async {
      await pump(
        tester,
        incident(summary: breach, checklist: checklist(done: 5)),
      );
      await tester.tap(button('Close incident'));
      await settle(tester);

      await expectMeetsWcagAa(tester);
    });

    testWidgets('closes a breach with its root cause and fix', (tester) async {
      final closed = incident(
        summary: incidentSummary(
          status: IncidentStatus.closed,
          classification: IncidentClassification.personalDataBreach,
          closedAt: fixtureNow,
        ),
        checklist: checklist(done: 6),
        rootCause: 'A leaked access key',
        fix: 'Rotated the key',
        closedBy: registrar,
      );
      when(() => close(any())).thenAnswer((_) async => Right(closed));
      await pump(
        tester,
        incident(summary: breach, checklist: checklist(done: 5)),
      );
      await tester.tap(button('Close incident'));
      await settle(tester);
      expect(find.text('Why it is not a personal-data breach'), findsNothing);
      await tester.tap(button('Close incident').last);
      await settle(tester);
      expect(find.text('Enter 5 to 4000 characters.'), findsNWidgets(2));
      verifyNever(() => close(any()));
      await tester.enterText(
        field(KezinTextArea, 'Root cause'),
        'A leaked access key',
      );
      await tester.enterText(field(KezinTextArea, 'Fix'), 'Rotated the key');
      await tester.tap(button('Close incident').last);
      await settle(tester);
      final params = closeParams();
      expect(params.request.rootCause, 'A leaked access key');
      expect(params.request.notBreachJustification, isNull);
      // The screen now shows the closed state and no control to change it.
      expect(find.text('Incident closed'), findsOneWidget);
      expect(find.text('Rotated the key'), findsOneWidget);
      for (final label in [
        'Close incident',
        'Record step',
        'Add note',
        'Notify users',
        'Edit',
        'Reopen',
        'Delete',
      ]) {
        expect(button(label), findsNothing, reason: label);
      }
    });

    testWidgets('closes as not a breach with the justification', (
      tester,
    ) async {
      when(() => close(any())).thenAnswer(
        (_) async => Right(
          incident(
            summary: incidentSummary(
              status: IncidentStatus.closed,
              classification: IncidentClassification.notPersonalDataBreach,
              closedAt: fixtureNow,
            ),
            checklist: checklist(done: 2),
            rootCause: 'A test export',
            fix: 'Deleted the export',
            notBreachJustification: 'Only synthetic data was in it',
            closedBy: registrar,
          ),
        ),
      );
      await pump(
        tester,
        incident(summary: notBreach, checklist: checklist(done: 2)),
      );
      await tester.tap(button('Close incident'));
      await settle(tester);
      expect(
        find.textContaining('without notifying the authorized body'),
        findsOneWidget,
      );
      await tester.enterText(
        field(KezinTextArea, 'Root cause'),
        'A test export',
      );
      await tester.enterText(
        field(KezinTextArea, 'Fix'),
        'Deleted the export',
      );
      // The justification is asked as well.
      await tester.tap(button('Close incident').last);
      await settle(tester);
      expect(find.text('Enter 5 to 4000 characters.'), findsOneWidget);
      verifyNever(() => close(any()));
      await tester.enterText(
        field(KezinTextArea, 'Why it is not a personal-data breach'),
        'Only synthetic data was in it',
      );
      await tester.tap(button('Close incident').last);
      await settle(tester);
      expect(
        closeParams().request.notBreachJustification,
        'Only synthetic data was in it',
      );
      expect(find.text('Only synthetic data was in it'), findsOneWidget);
    });

    testWidgets('missing steps are listed from the incident', (tester) async {
      when(() => close(any())).thenAnswer(
        (_) async => Left(_failure('INCIDENT_STEPS_INCOMPLETE')),
      );
      await pump(
        tester,
        incident(summary: breach, checklist: checklist(done: 3)),
      );
      await tester.tap(button('Close incident'));
      await settle(tester);
      await tester.enterText(
        field(KezinTextArea, 'Root cause'),
        'A leaked access key',
      );
      await tester.enterText(field(KezinTextArea, 'Fix'), 'Rotated the key');
      await tester.tap(button('Close incident').last);
      await settle(tester);
      expect(
        find.text(
          'The incident cannot be closed yet. Missing: '
          'Notify affected users, Remediate.',
        ),
        findsOneWidget,
      );
      expect(find.text('Close the incident'), findsWidgets);
    });

    testWidgets('an incident closed meanwhile shows its message and reloads', (
      tester,
    ) async {
      when(
        () => close(any()),
      ).thenAnswer((_) async => Left(_failure('INCIDENT_CLOSED')));
      await pump(
        tester,
        incident(summary: breach, checklist: checklist(done: 5)),
      );
      await tester.tap(button('Close incident'));
      await settle(tester);
      await tester.enterText(
        field(KezinTextArea, 'Root cause'),
        'A leaked access key',
      );
      await tester.enterText(field(KezinTextArea, 'Fix'), 'Rotated the key');
      await tester.tap(button('Close incident').last);
      await settle(tester);
      expect(
        find.text('This incident is closed and cannot be changed.'),
        findsOneWidget,
      );
      clearInteractions(get);
      await tester.tap(button('Cancel'));
      await settle(tester);
      verify(() => get(any())).called(1);
    });

    testWidgets('a closed incident shows its record and no control', (
      tester,
    ) async {
      await pump(
        tester,
        incident(
          summary: incidentSummary(
            status: IncidentStatus.closed,
            classification: IncidentClassification.personalDataBreach,
            closedAt: fixtureNow,
          ),
          checklist: checklist(done: 6),
          rootCause: 'A leaked access key',
          fix: 'Rotated the key',
          closedBy: registrar,
        ),
      );
      expect(find.text('Closing record'), findsOneWidget);
      expect(find.text('A leaked access key'), findsOneWidget);
      expect(find.textContaining('cannot be reopened'), findsWidgets);
      expect(button('Close incident'), findsNothing);
      expect(button('Reopen'), findsNothing);
    });
  });
}
