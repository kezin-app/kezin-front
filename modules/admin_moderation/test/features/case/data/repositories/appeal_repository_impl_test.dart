import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/common/data/fakes/fake_admin_api_error.dart';
import 'package:admin_moderation/src/features/case/data/datasources/appeal_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/automated_decision_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/fake_case_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/repositories/appeal_repository_impl.dart';
import 'package:admin_moderation/src/features/case/data/repositories/automated_decision_repository_impl.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_decision_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_subject.dart';
import 'package:admin_moderation/src/features/case/domain/entities/automated_decision.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAppeals extends Mock implements AppealRemoteDataSource {}

class _MockAutomated extends Mock
    implements AutomatedDecisionRemoteDataSource {}

class _FakeBody extends Fake implements AdminReportAppealDecisionRequest {}

const _request = AppealDecisionRequest(
  caseId: 'case-C-2026-0451',
  outcome: AppealOutcome.rejected,
  ruleCode: 'R6',
  reason: 'The decision was right.',
  templateId: 'template-1',
  text: 'It stays.',
);

void main() {
  setUpAll(() => registerFallbackValue(_FakeBody()));

  group('AppealRepositoryImpl', () {
    late _MockAppeals source;
    late AppealRepositoryImpl repository;

    setUp(() {
      source = _MockAppeals();
      repository = AppealRepositoryImpl(source);
    });

    test('the decision is sent as the contract body', () async {
      final cases = FakeCaseRemoteDataSource.withClock(
        () => DateTime.utc(2026, 11, 27, 10),
      );
      when(
        () => source.decideAppeal(
          caseId: any(named: 'caseId'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) => cases.getCase('case-C-2026-0451'));

      final result = await repository.decideAppeal(_request);

      final captured =
          verify(
                () => source.decideAppeal(
                  caseId: 'case-C-2026-0451',
                  body: captureAny(named: 'body'),
                ),
              ).captured.single
              as AdminReportAppealDecisionRequest;
      expect(
        captured.appealOutcome,
        AdminReportAppealDecisionRequestAppealOutcome.rejected,
      );
      expect(captured.ruleCode.value, 'R6');
      expect(captured.reason, 'The decision was right.');
      expect(captured.templateId, 'template-1');
      expect(captured.replyText, 'It stays.');
      final detail = result.getOrElse(() => throw StateError('failed'));
      expect(detail.appealSubject?.type, AppealSubjectType.moderationDecision);
      expect(detail.appealSubject?.decidedBy?.displayName, 'Admin');
      expect(detail.canDecideAppeal, isTrue);
    });

    test('a failure carries the server code and the retry time', () async {
      when(
        () => source.decideAppeal(
          caseId: any(named: 'caseId'),
          body: any(named: 'body'),
        ),
      ).thenThrow(
        fakeAdminApiError(
          path: '/v1/admin/reports/cases/x/appeal-decision',
          method: 'POST',
          statusCode: 409,
          errorCode: 'ADMIN_REPORT_APPEAL_PAUSE_ACTIVE',
          retryAt: DateTime.utc(2026, 11, 28, 10),
        ),
      );

      final result = await repository.decideAppeal(_request);

      final failure = result.fold((f) => f, (_) => null);
      expect(failure, isA<AdminApiFailure>());
      expect(
        (failure! as AdminApiFailure).errorCode,
        'ADMIN_REPORT_APPEAL_PAUSE_ACTIVE',
      );
      expect(
        (failure as AdminApiFailure).retryAt,
        DateTime.utc(2026, 11, 28, 10),
      );
    });
  });

  group('AutomatedDecisionRepositoryImpl', () {
    late _MockAutomated source;
    late AutomatedDecisionRepositoryImpl repository;

    setUp(() {
      source = _MockAutomated();
      repository = AutomatedDecisionRepositoryImpl(source);
    });

    test('the decisions are mapped', () async {
      when(() => source.listForUser('user-1')).thenAnswer(
        (_) async => AdminReportAutomatedDecisionPageResponse(
          items: [
            AdminReportAutomatedDecision(
              automatedDecisionId: 'ad-1',
              userId: 'user-1',
              decisionType:
                  AdminReportAutomatedDecisionDecisionType.approvalOnlyJoining,
              subjectId: null,
              metricName: 'no_show_share',
              metricValue: 35,
              threshold: 30,
              unit: AdminReportAutomatedDecisionUnit.percent,
              status: AdminReportAutomatedDecisionStatus.lifted,
              appliedAt: DateTime.utc(2026, 11, 20),
              endsAt: DateTime.utc(2026, 12, 20),
              liftedAt: DateTime.utc(2026, 11, 26),
              liftReason: LiftReason.appealUpheld,
            ),
          ],
          pagination: const PaginationMeta(
            page: 1,
            limit: 100,
            totalItems: 1,
            totalPages: 1,
            hasNext: false,
            hasPrevious: false,
          ),
        ),
      );

      final result = await repository.listForUser('user-1');

      final decision = result.getOrElse(() => []).single;
      expect(decision.type, AutomatedDecisionType.approvalOnlyJoining);
      expect(decision.unit, AutomatedDecisionUnit.percent);
      expect(decision.isLifted, isTrue);
      expect(decision.liftReason, ActionLiftReason.appealUpheld);
      expect(decision.metricValue, 35);
      expect(decision.threshold, 30);
    });

    test('a failure is a failure with the server code', () async {
      when(() => source.listForUser(any())).thenThrow(
        fakeAdminApiError(
          path: '/v1/admin/reports/automated-decisions',
          method: 'GET',
          statusCode: 403,
          errorCode: 'FORBIDDEN',
        ),
      );

      final result = await repository.listForUser('user-1');

      expect(result.fold((f) => f.details?.statusCode, (_) => null), 403);
    });
  });
}
