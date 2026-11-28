import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:core/core.dart';

abstract class ReplyRepository {
  /// `admin_reports_list_reply_templates` for [purpose] (the reporter reply
  /// unless said otherwise, BRQ-13 S1 step 5; the appeal reply, A10), in the
  /// interface language.
  FutureEither<List<ReplyTemplate>> listTemplates({
    ReplyTemplatePurpose purpose = ReplyTemplatePurpose.reporterReply,
  });

  /// `admin_reports_reply_to_case`: sends the reply and answers with the
  /// case as the server has it now (status, reply, appeal date). Fails with
  /// a core `Failure`; the server's `details.error_code` says why (reply not
  /// allowed, action required, template not found, case not found).
  FutureEither<CaseDetail> replyToCase(ReplyRequest request);
}
