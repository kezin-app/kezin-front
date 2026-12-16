import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/repositories/incident_repository.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/get_authority_notice_use_case.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/notify_incident_users_use_case.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/record_incident_step_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/incident_fixtures.dart';
import '../../../helpers/log_fixtures.dart';

class _MockRepository extends Mock implements IncidentRepository {}

String? _code(Either<Failure, Object?> result) {
  final failure = result.swap().toOption().toNullable();
  return failure is AdminApiFailure ? failure.errorCode : null;
}

const _id = '10000000-0000-4000-8000-000000000011';
const _userId = '20000000-0000-4000-8000-000000000001';

RecordStepRequest _step({
  IncidentStepKind kind = IncidentStepKind.contain,
  String? note,
  String? evidence,
  IncidentClassification? classification,
}) => RecordStepRequest(
  kind: kind,
  doneAt: fixtureNow,
  note: note,
  evidenceRef: evidence,
  classification: classification,
);

NotifyUsersRequest _notice({
  IncidentNoticeAudience audience = IncidentNoticeAudience.allActiveUsers,
  List<String> ids = const [],
  bool sms = false,
  String ru = 'Текст',
  String kk = 'Мәтін',
  String en = 'Text',
}) => NotifyUsersRequest(
  audience: audience,
  userIds: ids,
  sms: sms,
  textRu: ru,
  textKk: kk,
  textEn: en,
);

void main() {
  late _MockRepository repository;
  late MockSession session;
  late RecordIncidentStepUseCase record;
  late GetAuthorityNoticeUseCase notice;
  late NotifyIncidentUsersUseCase notify;

  setUpAll(() {
    registerFallbackValue(_step());
    registerFallbackValue(_notice());
  });

  setUp(() {
    repository = _MockRepository();
    session = MockSession();
    when(() => session.currentStaff).thenReturn(staffOf(AdminStaffRole.admin));
    when(
      () => repository.recordStep(any(), any()),
    ).thenAnswer((_) async => Right(incident()));
    when(() => repository.notifyUsers(any(), any())).thenAnswer(
      (_) async => Right(incident()),
    );
    when(() => repository.authorityNotice(any())).thenAnswer(
      (_) async => Right(
        AuthorityNotice(
          incidentId: _id,
          operatorName: 'Operator',
          operatorContact: 'privacy@example.test',
          ru: 'ru',
          kk: 'kk',
          generatedAt: fixtureNow,
        ),
      ),
    );
    record = RecordIncidentStepUseCase(repository, session);
    notice = GetAuthorityNoticeUseCase(repository, session);
    notify = NotifyIncidentUsersUseCase(repository, session);
  });

  RecordIncidentStepParams params(RecordStepRequest request) =>
      RecordIncidentStepParams(incidentId: _id, request: request);

  group('roles', () {
    for (final role in [AdminStaffRole.moderator, AdminStaffRole.support]) {
      test('${role.name} makes no request and is forbidden', () async {
        when(() => session.currentStaff).thenReturn(staffOf(role));
        expect(_code(await record(params(_step()))), 'FORBIDDEN');
        expect(_code(await notice(_id)), 'FORBIDDEN');
        expect(
          _code(
            await notify(
              NotifyIncidentUsersParams(incidentId: _id, request: _notice()),
            ),
          ),
          'FORBIDDEN',
        );
        verifyZeroInteractions(repository);
      });
    }

    test('super admin may record, read the notice and notify', () async {
      when(
        () => session.currentStaff,
      ).thenReturn(staffOf(AdminStaffRole.superAdmin));
      expect((await record(params(_step()))).isRight(), isTrue);
      expect((await notice(_id)).isRight(), isTrue);
    });
  });

  group('RecordIncidentStepUseCase', () {
    test('sends a trimmed note and evidence', () async {
      await record(
        params(_step(note: '  Rotated the key  ', evidence: ' TICKET-1 ')),
      );
      final sent =
          verify(
                () => repository.recordStep(_id, captureAny()),
              ).captured.single
              as RecordStepRequest;
      expect(sent.note, 'Rotated the key');
      expect(sent.evidenceRef, 'TICKET-1');
    });

    test('blank note and evidence are not sent', () async {
      await record(params(_step(note: '  ', evidence: '')));
      final sent =
          verify(
                () => repository.recordStep(_id, captureAny()),
              ).captured.single
              as RecordStepRequest;
      expect(sent.note, isNull);
      expect(sent.evidenceRef, isNull);
    });

    test(
      'assess without a classification is refused before a request',
      () async {
        for (final classification in [
          null,
          IncidentClassification.undetermined,
        ]) {
          final result = await record(
            params(
              _step(
                kind: IncidentStepKind.assess,
                classification: classification,
              ),
            ),
          );
          expect(_code(result), 'INCIDENT_CLASSIFICATION_REQUIRED');
        }
        verifyNever(() => repository.recordStep(any(), any()));
      },
    );

    test('assess sends its classification, other steps never do', () async {
      await record(
        params(
          _step(
            kind: IncidentStepKind.assess,
            classification: IncidentClassification.personalDataBreach,
          ),
        ),
      );
      await record(
        params(
          _step(classification: IncidentClassification.personalDataBreach),
        ),
      );
      final sent = verify(
        () => repository.recordStep(_id, captureAny()),
      ).captured.cast<RecordStepRequest>();
      expect(sent[0].classification, IncidentClassification.personalDataBreach);
      expect(sent[1].classification, isNull);
    });

    test('a note needs a text', () async {
      expect(
        _code(await record(params(_step(kind: IncidentStepKind.note)))),
        'VALIDATION_ERROR',
      );
      expect(
        (await record(
          params(_step(kind: IncidentStepKind.note, note: 'Correction')),
        )).isRight(),
        isTrue,
      );
    });

    test('notify users is never recorded as a step', () async {
      expect(
        _code(await record(params(_step(kind: IncidentStepKind.notifyUsers)))),
        'VALIDATION_ERROR',
      );
    });

    test('texts over the limits are refused before a request', () async {
      expect(
        _code(await record(params(_step(note: 'n' * 4001)))),
        'VALIDATION_ERROR',
      );
      expect(
        _code(await record(params(_step(evidence: 'e' * 501)))),
        'VALIDATION_ERROR',
      );
      verifyNever(() => repository.recordStep(any(), any()));
    });

    test('keeps the order and closed failures of the server', () async {
      for (final code in ['INCIDENT_STEP_ORDER_INVALID', 'INCIDENT_CLOSED']) {
        when(() => repository.recordStep(any(), any())).thenAnswer(
          (_) async => Left(
            AdminApiFailure(
              source: 'test',
              statusCode: 409,
              errorCode: code,
              details: const FailureDetails(statusCode: 409),
            ),
          ),
        );
        expect(_code(await record(params(_step()))), code);
      }
    });
  });

  group('NotifyIncidentUsersUseCase', () {
    Future<Either<Failure, Incident>> run(NotifyUsersRequest request) =>
        notify(NotifyIncidentUsersParams(incidentId: _id, request: request));

    test(
      'a blank text of any language is INCIDENT_NOTICE_TEXT_MISSING',
      () async {
        for (final request in [
          _notice(ru: ' '),
          _notice(kk: ''),
          _notice(en: '  '),
        ]) {
          expect(_code(await run(request)), 'INCIDENT_NOTICE_TEXT_MISSING');
        }
        verifyNever(() => repository.notifyUsers(any(), any()));
      },
    );

    test('a listed audience needs valid identifiers', () async {
      const listed = IncidentNoticeAudience.listedUsers;
      expect(_code(await run(_notice(audience: listed))), 'VALIDATION_ERROR');
      expect(
        _code(await run(_notice(audience: listed, ids: ['not-an-id']))),
        'VALIDATION_ERROR',
      );
      verifyNever(() => repository.notifyUsers(any(), any()));
      expect(
        (await run(_notice(audience: listed, ids: [_userId, _userId])))
            .isRight(),
        isTrue,
      );
      final sent =
          verify(
                () => repository.notifyUsers(_id, captureAny()),
              ).captured.single
              as NotifyUsersRequest;
      expect(sent.userIds, [_userId]);
    });

    test('all active users sends no identifiers', () async {
      await run(_notice(ids: [_userId], sms: true));
      final sent =
          verify(
                () => repository.notifyUsers(_id, captureAny()),
              ).captured.single
              as NotifyUsersRequest;
      expect(sent.audience, IncidentNoticeAudience.allActiveUsers);
      expect(sent.userIds, isEmpty);
      expect(sent.sms, isTrue);
    });

    test('a text over 1000 characters is refused', () async {
      expect(_code(await run(_notice(en: 'x' * 1001))), 'VALIDATION_ERROR');
    });

    test('keeps the closed failure of the server', () async {
      when(() => repository.notifyUsers(any(), any())).thenAnswer(
        (_) async => const Left(
          AdminApiFailure(
            source: 'test',
            statusCode: 409,
            errorCode: 'INCIDENT_CLOSED',
            details: FailureDetails(statusCode: 409),
          ),
        ),
      );
      expect(_code(await run(_notice())), 'INCIDENT_CLOSED');
    });
  });
}
