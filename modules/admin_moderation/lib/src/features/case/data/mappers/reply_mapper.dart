import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_moderation/src/features/case/domain/entities/appeal_subject.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_enums.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';

extension ReplyTemplateMapper on api.AdminReportReplyTemplate {
  ReplyTemplate toEntity() => ReplyTemplate(
    id: templateId,
    title: title,
    body: body,
    outcome: switch (outcome) {
      api.AdminReportReplyTemplateOutcome.actionTaken =>
        CaseOutcome.actionTaken,
      api.AdminReportReplyTemplateOutcome.noViolationFound =>
        CaseOutcome.noViolationFound,
      _ => null,
    },
    appealOutcome: switch (outcome) {
      api.AdminReportReplyTemplateOutcome.upheld => AppealOutcome.upheld,
      api.AdminReportReplyTemplateOutcome.rejected => AppealOutcome.rejected,
      _ => null,
    },
  );
}

extension ReplyRequestMapper on ReplyRequest {
  api.AdminReportReplyRequest toApi() => api.AdminReportReplyRequest(
    outcome: switch (outcome) {
      CaseOutcome.actionTaken => api.AdminReportOutcome.actionTaken,
      CaseOutcome.noViolationFound => api.AdminReportOutcome.noViolationFound,
    },
    templateId: templateId,
    replyText: text,
    applyToGroup: applyToGroup,
    isBadFaith: isBadFaith,
  );
}
