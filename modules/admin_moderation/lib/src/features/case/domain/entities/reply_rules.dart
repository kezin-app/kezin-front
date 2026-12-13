import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';

/// What is wrong with a reply form.
enum ReplyFieldError {
  outcomeMissing,
  templateMissing,
  textMissing,
  textTooLong,

  /// A placeholder such as `{name}` is still in the text. The server fills
  /// in `{case_number}` itself, so that one may stay.
  placeholderLeft,
}

/// The rules of the reasoned reply (BRQ-13 S1 step 5; BRQ-11 A8, R4).
abstract final class ReplyRules {
  /// Longest reply the contract accepts.
  static const textMaxLength = 4000;

  static final _placeholder = RegExp(r'\{[A-Za-z_]+\}');

  /// The errors of the form fields; empty when it can be sent.
  static Set<ReplyFieldError> validate({
    required CaseOutcome? outcome,
    required String? templateId,
    required String text,
  }) {
    final trimmed = text.trim();
    return {
      if (outcome == null) ReplyFieldError.outcomeMissing,
      if (templateId == null) ReplyFieldError.templateMissing,
      if (trimmed.isEmpty) ReplyFieldError.textMissing,
      if (trimmed.length > textMaxLength) ReplyFieldError.textTooLong,
      if (_placeholder.hasMatch(
        trimmed.replaceAll(ReplyTemplate.caseNumberPlaceholder, ''),
      ))
        ReplyFieldError.placeholderLeft,
    };
  }

  /// Whether the case already has an action that stands: not reverted, not
  /// rejected by the owner module and not a restore. "Action taken" needs
  /// one (`ADMIN_REPORT_ACTION_REQUIRED`).
  static bool hasActionTaken(CaseDetail detail) => detail.actions.any(
    (action) =>
        action.status != CaseActionStatus.reverted &&
        action.rejectedAt == null &&
        action.type != CaseActionType.restore,
  );
}
