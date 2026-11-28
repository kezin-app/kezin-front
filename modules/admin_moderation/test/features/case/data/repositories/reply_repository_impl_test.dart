import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/common/data/fakes/fake_admin_api_error.dart';
import 'package:admin_moderation/src/features/case/data/datasources/fake_case_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/datasources/reply_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/repositories/reply_repository_impl.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_subject.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSource extends Mock implements ReplyRemoteDataSource {}

void main() {
  late _MockSource source;
  late ReplyRepositoryImpl repository;
  final now = DateTime.utc(2026, 11, 27, 10);

  setUpAll(() {
    registerFallbackValue(
      const AdminReportReplyRequest(
        outcome: AdminReportOutcome.actionTaken,
        templateId: 'x',
        replyText: 'x',
        applyToGroup: false,
        isBadFaith: false,
      ),
    );
  });

  setUp(() {
    source = _MockSource();
    repository = ReplyRepositoryImpl(source);
  });

  test('the templates are mapped with their outcome', () async {
    when(() => source.listTemplates(AdminReportTemplatePurpose.reporterReply))
        .thenAnswer(
          (_) async => const AdminReportReplyTemplatePageResponse(
            items: [
              AdminReportReplyTemplate(
                templateId: 't-1',
                purpose: AdminReportTemplatePurpose.reporterReply,
                outcome: AdminReportReplyTemplateOutcome.noViolationFound,
                title: 'No violation found',
                body: 'Body {case_number}',
              ),
              AdminReportReplyTemplate(
                templateId: 't-2',
                purpose: AdminReportTemplatePurpose.reporterReply,
                outcome: null,
                title: 'Short',
                body: 'Hi',
              ),
              AdminReportReplyTemplate(
                templateId: 't-3',
                purpose: AdminReportTemplatePurpose.reporterReply,
                outcome: AdminReportReplyTemplateOutcome.upheld,
                title: 'Upheld',
                body: 'Hi',
              ),
            ],
            pagination: PaginationMeta(
              page: 1,
              limit: 100,
              totalItems: 3,
              totalPages: 1,
              hasNext: false,
              hasPrevious: false,
            ),
          ),
        );

    final templates = (await repository.listTemplates()).getOrElse(
      () => throw StateError('failed'),
    );

    expect(templates.map((t) => t.id), ['t-1', 't-2', 't-3']);
    expect(templates[0].outcome, CaseOutcome.noViolationFound);
    expect(templates[1].outcome, isNull);
    // An outcome of an appeal reply is not one a reporter reply offers.
    expect(templates[2].outcome, isNull);
    expect(templates[2].appealOutcome, AppealOutcome.upheld);
  });

  test(
    'the appeal reply purpose asks the server for appeal templates',
    () async {
      when(() => source.listTemplates(AdminReportTemplatePurpose.appealReply))
          .thenAnswer(
            (_) async => const AdminReportReplyTemplatePageResponse(
              items: [
                AdminReportReplyTemplate(
                  templateId: 'a-1',
                  purpose: AdminReportTemplatePurpose.appealReply,
                  outcome: AdminReportReplyTemplateOutcome.rejected,
                  title: 'Rejected',
                  body: 'Body',
                ),
              ],
              pagination: PaginationMeta(
                page: 1,
                limit: 100,
                totalItems: 1,
                totalPages: 1,
                hasNext: false,
                hasPrevious: false,
              ),
            ),
          );

      final templates = (await repository.listTemplates(
        purpose: ReplyTemplatePurpose.appealReply,
      )).getOrElse(() => throw StateError('failed'));

      expect(templates.single.appealOutcome, AppealOutcome.rejected);
      expect(templates.single.fitsAppeal(AppealOutcome.upheld), isFalse);
      expect(templates.single.fitsAppeal(null), isTrue);
    },
  );

  test('a failed list is a failure with the server code', () async {
    when(() => source.listTemplates(AdminReportTemplatePurpose.reporterReply))
        .thenThrow(
          fakeAdminApiError(
            path: '/v1/admin/reports/reply-templates',
            method: 'GET',
            statusCode: 403,
            errorCode: 'FORBIDDEN',
          ),
        );

    final result = await repository.listTemplates();

    expect(result.fold((f) => f.details?.statusCode, (_) => null), 403);
  });

  test(
    'the reply is sent as the contract body and the case is mapped',
    () async {
      final cases = FakeCaseRemoteDataSource.withClock(() => now);
      when(
        () => source.replyToCase(
          caseId: any(named: 'caseId'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) => cases.getCase('case-C-2026-0412'));

      final result = await repository.replyToCase(
        const ReplyRequest(
          caseId: 'case-C-2026-0412',
          outcome: CaseOutcome.noViolationFound,
          templateId: 't-1',
          text: 'Text',
          applyToGroup: true,
          isBadFaith: true,
        ),
      );

      expect(result.isRight(), isTrue);
      final body =
          verify(
                () => source.replyToCase(
                  caseId: 'case-C-2026-0412',
                  body: captureAny(named: 'body'),
                ),
              ).captured.single
              as AdminReportReplyRequest;
      expect(body.outcome, AdminReportOutcome.noViolationFound);
      expect(body.templateId, 't-1');
      expect(body.replyText, 'Text');
      expect(body.applyToGroup, isTrue);
      expect(body.isBadFaith, isTrue);
    },
  );

  test('a refused reply is a failure with the server code', () async {
    when(
      () => source.replyToCase(
        caseId: any(named: 'caseId'),
        body: any(named: 'body'),
      ),
    ).thenThrow(
      fakeAdminApiError(
        path: '/v1/admin/reports/cases/x/reply',
        method: 'POST',
        statusCode: 409,
        errorCode: 'ADMIN_REPORT_ACTION_REQUIRED',
      ),
    );

    final result = await repository.replyToCase(
      const ReplyRequest(
        caseId: 'x',
        outcome: CaseOutcome.actionTaken,
        templateId: 't',
        text: 'Text',
      ),
    );

    final code = result.fold(
      (f) => f is AdminApiFailure ? f.errorCode : null,
      (_) => null,
    );
    expect(code, 'ADMIN_REPORT_ACTION_REQUIRED');
  });
}
