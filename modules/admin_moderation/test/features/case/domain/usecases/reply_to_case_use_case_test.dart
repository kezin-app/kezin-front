import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/common/domain/entities/report_case_status.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_request.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/reply_repository.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/reply_to_case_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../helpers/case_fixtures.dart';

class _MockReplies extends Mock implements ReplyRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'staff-1',
  email: 'm@example.test',
  displayName: 'M',
  role: role,
);

ReplyToCaseParams _params({
  CaseDetail? detail,
  CaseOutcome outcome = CaseOutcome.noViolationFound,
  String text = '  We reviewed your report.  ',
  bool toGroup = false,
  bool badFaith = false,
}) => ReplyToCaseParams(
  detail: detail ?? caseDetail(status: ReportCaseStatus.triaged),
  outcome: outcome,
  templateId: 'template-1',
  text: text,
  applyToGroup: toGroup,
  isBadFaith: badFaith,
);

String? _code(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : null,
  (_) => null,
);

CaseGroupSummary _group({
  CaseGroupKind kind = CaseGroupKind.target,
  CaseGroupStatus status = CaseGroupStatus.open,
}) => CaseGroupSummary(
  groupId: 'group-1',
  kind: kind,
  status: status,
  memberCount: 3,
);

void main() {
  late _MockReplies replies;
  late _MockSession session;
  late ReplyToCaseUseCase useCase;

  setUpAll(() {
    registerFallbackValue(
      const ReplyRequest(
        caseId: 'x',
        outcome: CaseOutcome.actionTaken,
        templateId: 'x',
        text: 'x',
      ),
    );
  });

  setUp(() {
    replies = _MockReplies();
    session = _MockSession();
    useCase = ReplyToCaseUseCase(replies, session);
    when(
      () => session.currentStaff,
    ).thenReturn(_staff(AdminStaffRole.moderator));
    when(
      () => replies.replyToCase(any()),
    ).thenAnswer(
      (_) async => Right(caseDetail(status: ReportCaseStatus.answered)),
    );
  });

  ReplyRequest sent() =>
      verify(() => replies.replyToCase(captureAny())).captured.single
          as ReplyRequest;

  for (final role in [
    AdminStaffRole.moderator,
    AdminStaffRole.admin,
    AdminStaffRole.superAdmin,
  ]) {
    test('${role.name} sends the reply with the trimmed text', () async {
      when(() => session.currentStaff).thenReturn(_staff(role));

      final result = await useCase(_params());

      expect(result.isRight(), isTrue);
      final request = sent();
      expect(request.caseId, 'case-1');
      expect(request.outcome, CaseOutcome.noViolationFound);
      expect(request.templateId, 'template-1');
      expect(request.text, 'We reviewed your report.');
    });
  }

  test('support gets forbidden and nothing is sent', () async {
    when(
      () => session.currentStaff,
    ).thenReturn(_staff(AdminStaffRole.support));

    final result = await useCase(_params());

    expect(_code(result), 'FORBIDDEN');
    verifyNever(() => replies.replyToCase(any()));
  });

  test('nobody signed in is unauthorized and nothing is sent', () async {
    when(() => session.currentStaff).thenReturn(null);

    final result = await useCase(_params());

    expect(result.fold((f) => f, (_) => null), isA<UnauthorizedFailure>());
    verifyNever(() => replies.replyToCase(any()));
  });

  test(
    'action taken without an action is refused before any request',
    () async {
      final result = await useCase(_params(outcome: CaseOutcome.actionTaken));

      expect(_code(result), 'ADMIN_REPORT_ACTION_REQUIRED');
      verifyNever(() => replies.replyToCase(any()));
    },
  );

  test('action taken with an action on the case is sent', () async {
    final detail = caseDetail(
      status: ReportCaseStatus.decided,
      actions: [caseAction()],
    );

    final result = await useCase(
      _params(detail: detail, outcome: CaseOutcome.actionTaken),
    );

    expect(result.isRight(), isTrue);
    expect(sent().outcome, CaseOutcome.actionTaken);
  });

  test(
    'a case that cannot be answered is refused before any request',
    () async {
      final result = await useCase(
        _params(detail: caseDetail(status: ReportCaseStatus.answered)),
      );

      expect(_code(result), 'ADMIN_REPORT_REPLY_NOT_ALLOWED');
      verifyNever(() => replies.replyToCase(any()));
    },
  );

  test('an empty text and an unfinished placeholder are refused', () async {
    expect(_code(await useCase(_params(text: '   '))), 'VALIDATION_ERROR');
    expect(
      _code(await useCase(_params(text: 'Dear {name}'))),
      'VALIDATION_ERROR',
    );
    verifyNever(() => replies.replyToCase(any()));
  });

  test('the group flag is sent for a case in a target group', () async {
    await useCase(
      _params(
        detail: caseDetail(group: _group(), status: ReportCaseStatus.triaged),
        toGroup: true,
      ),
    );

    expect(sent().applyToGroup, isTrue);
  });

  test(
    'the group flag is dropped for no group and for an invitation file',
    () async {
      await useCase(_params(toGroup: true));
      expect(sent().applyToGroup, isFalse);

      await useCase(
        _params(
          detail: caseDetail(
            group: _group(kind: CaseGroupKind.invitationSender),
            status: ReportCaseStatus.triaged,
          ),
          toGroup: true,
        ),
      );
      expect(sent().applyToGroup, isFalse);
    },
  );

  test('bad faith is sent only with no violation found', () async {
    await useCase(_params(badFaith: true));
    expect(sent().isBadFaith, isTrue);

    final detail = caseDetail(
      status: ReportCaseStatus.decided,
      actions: [caseAction()],
    );
    await useCase(
      _params(detail: detail, outcome: CaseOutcome.actionTaken, badFaith: true),
    );
    expect(sent().isBadFaith, isFalse);
  });

  test('a failure of the repository is returned', () async {
    when(() => replies.replyToCase(any())).thenAnswer(
      (_) async => const Left(UnauthorizedFailure(source: 'test')),
    );

    final result = await useCase(_params());

    expect(result.isLeft(), isTrue);
  });
}
