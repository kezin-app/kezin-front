import 'package:admin_moderation/src/features/case/domain/entities/appeal_rules.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_subject.dart';
import 'package:flutter_test/flutter_test.dart';

Set<AppealFieldError> _validate({
  AppealOutcome? outcome = AppealOutcome.upheld,
  String? rule = 'P3',
  String? reason = "The photo is the user's own.",
  String? template = 'template-1',
  String text = 'We reversed the decision.',
}) => AppealRules.validate(
  outcome: outcome,
  ruleCode: rule,
  reason: reason,
  templateId: template,
  text: text,
);

void main() {
  test('a complete form has no error', () {
    expect(_validate(), isEmpty);
    expect(_validate(outcome: AppealOutcome.rejected), isEmpty);
  });

  test('an outcome is needed and "resolved" is not one a moderator picks', () {
    expect(_validate(outcome: null), {AppealFieldError.outcomeMissing});
    expect(
      _validate(outcome: AppealOutcome.resolved),
      {AppealFieldError.outcomeMissing},
    );
  });

  test('the rule must be one of P1 to P19 or R1 to R17', () {
    expect(_validate(rule: null), {AppealFieldError.ruleMissing});
    expect(_validate(rule: 'P20'), {AppealFieldError.ruleMissing});
    expect(_validate(rule: 'R17'), isEmpty);
  });

  test('the reason, the template and the text are needed', () {
    expect(_validate(reason: '  '), {AppealFieldError.reasonMissing});
    expect(_validate(template: null), {AppealFieldError.templateMissing});
    expect(_validate(text: ' '), {AppealFieldError.textMissing});
  });

  test(
    'a placeholder left in the text or a text that is too long is refused',
    () {
      expect(
        _validate(text: 'Dear {name}, we reversed it.'),
        {AppealFieldError.placeholderLeft},
      );
      expect(
        _validate(text: 'a' * 4001),
        {AppealFieldError.textTooLong},
      );
    },
  );
}
