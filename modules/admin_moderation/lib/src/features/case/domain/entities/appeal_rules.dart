import 'package:admin_moderation/src/features/case/domain/entities/action_rules.dart';
import 'package:admin_moderation/src/features/case/domain/entities/appeal_subject.dart';
import 'package:admin_moderation/src/features/case/domain/entities/moderation_rule.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_rules.dart';

/// What is wrong with an appeal decision form.
enum AppealFieldError {
  outcomeMissing,
  ruleMissing,
  reasonMissing,
  templateMissing,
  textMissing,
  textTooLong,

  /// A placeholder such as `{name}` is still in the text.
  placeholderLeft,
}

/// The rules of the decision on an appeal (BRQ-13 A4, A10; BRQ-11 S4): the
/// outcome, the rule and reason the revert cites, a template and the reply.
/// The server stays the authority.
abstract final class AppealRules {
  static final _placeholder = RegExp(r'\{[A-Za-z_]+\}');

  /// The errors of the form fields; empty when it can be sent.
  static Set<AppealFieldError> validate({
    required AppealOutcome? outcome,
    required String? ruleCode,
    required String? reason,
    required String? templateId,
    required String text,
  }) {
    final trimmed = text.trim();
    return {
      if (outcome != AppealOutcome.upheld && outcome != AppealOutcome.rejected)
        AppealFieldError.outcomeMissing,
      if (ModerationRule.byCode(ruleCode) == null) AppealFieldError.ruleMissing,
      if ((reason ?? '').trim().isEmpty) AppealFieldError.reasonMissing,
      if (templateId == null) AppealFieldError.templateMissing,
      if (trimmed.isEmpty) AppealFieldError.textMissing,
      if (trimmed.length > ReplyRules.textMaxLength)
        AppealFieldError.textTooLong,
      if (_placeholder.hasMatch(trimmed)) AppealFieldError.placeholderLeft,
    };
  }

  /// Longest reason the form accepts.
  static const reasonMaxLength = ActionRules.reasonMaxLength;
}
