import 'package:admin_moderation/src/features/case/domain/entities/automated_decision.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/automated_decision_repository.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/reply_repository.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_appeal_templates_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/list_automated_decisions_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockReplies extends Mock implements ReplyRepository {}

class _MockDecisions extends Mock implements AutomatedDecisionRepository {}

void main() {
  test('the appeal templates are asked for with the appeal purpose', () async {
    final replies = _MockReplies();
    when(
      () => replies.listTemplates(purpose: ReplyTemplatePurpose.appealReply),
    ).thenAnswer(
      (_) async => const Right([
        ReplyTemplate(id: 'a', title: 'Upheld', body: 'Body'),
      ]),
    );

    final result = await ListAppealTemplatesUseCase(replies)(const NoParams());

    expect(result.getOrElse(() => []).single.id, 'a');
    verify(
      () => replies.listTemplates(purpose: ReplyTemplatePurpose.appealReply),
    ).called(1);
  });

  test('the automated decisions are read for the user', () async {
    final decisions = _MockDecisions();
    when(() => decisions.listForUser('user-1')).thenAnswer(
      (_) async => Right([
        AutomatedDecision(
          id: 'ad-1',
          userId: 'user-1',
          type: AutomatedDecisionType.invitationCooldown,
          metricName: 'invitation_reports_30d',
          metricValue: 4,
          threshold: 3,
          unit: AutomatedDecisionUnit.count,
          isLifted: false,
          appliedAt: DateTime.utc(2026, 11, 26),
        ),
      ]),
    );

    final result = await ListAutomatedDecisionsUseCase(decisions)(
      const ListAutomatedDecisionsParams('user-1'),
    );

    expect(result.getOrElse(() => []).single.id, 'ad-1');
  });
}
