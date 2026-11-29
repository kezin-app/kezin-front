import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file_rules.dart';
import 'package:flutter_test/flutter_test.dart';

Set<InvitationFileFieldError> _validate({
  InvitationFileDecision? decision = InvitationFileDecision.warning,
  String? rule = 'R11',
  String? reason = 'Facts.',
  int? days,
  String? template = 'template-1',
  bool confirms = false,
}) => InvitationFileRules.validate(
  decision: decision,
  ruleCode: rule,
  reason: reason,
  days: days,
  templateId: template,
  confirmsAutomated: confirms,
);

void main() {
  test('a complete warning has no error', () {
    expect(_validate(), isEmpty);
  });

  test('no violation needs only a template', () {
    expect(
      _validate(
        decision: InvitationFileDecision.noViolation,
        rule: null,
        reason: null,
      ),
      isEmpty,
    );
    expect(
      _validate(
        decision: InvitationFileDecision.noViolation,
        rule: null,
        reason: null,
        template: null,
      ),
      {InvitationFileFieldError.templateMissing},
    );
  });

  test('a measure needs a rule and a reason', () {
    expect(_validate(rule: null, reason: '  '), {
      InvitationFileFieldError.ruleMissing,
      InvitationFileFieldError.reasonMissing,
    });
  });

  test(
    'a cooldown lasts 7 to 30 days unless it confirms the automatic one',
    () {
      const cooldown = InvitationFileDecision.invitationCooldown;
      expect(_validate(decision: cooldown, days: 6), {
        InvitationFileFieldError.daysInvalid,
      });
      expect(_validate(decision: cooldown, days: 31), {
        InvitationFileFieldError.daysInvalid,
      });
      expect(_validate(decision: cooldown), {
        InvitationFileFieldError.daysInvalid,
      });
      expect(_validate(decision: cooldown, days: 7), isEmpty);
      expect(_validate(decision: cooldown, days: 30), isEmpty);
      expect(_validate(decision: cooldown, confirms: true), isEmpty);
    },
  );

  test('nothing chosen is an error', () {
    expect(_validate(decision: null), {
      InvitationFileFieldError.decisionMissing,
    });
  });

  test('the reply says action taken for a measure only', () {
    expect(
      InvitationFileRules.outcomeOf(InvitationFileDecision.noViolation),
      CaseOutcome.noViolationFound,
    );
    expect(
      InvitationFileRules.outcomeOf(InvitationFileDecision.warning),
      CaseOutcome.actionTaken,
    );
    expect(
      InvitationFileRules.outcomeOf(InvitationFileDecision.invitationCooldown),
      CaseOutcome.actionTaken,
    );
  });
}
