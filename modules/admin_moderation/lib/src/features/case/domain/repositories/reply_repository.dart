import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:core/core.dart';

abstract class ReplyRepository {
  /// `admin_reports_list_reply_templates` for the purpose `reporter_reply`,
  /// in the interface language (BRQ-13 S1 step 5).
  FutureEither<List<ReplyTemplate>> listTemplates();

  /// `admin_reports_reply_to_case`: sends the reply and answers with the
  /// case as the server has it now (status, reply, appeal date). Fails with
  /// a core `Failure`; the server's `details.error_code` says why (reply not
  /// allowed, action required, template not found, case not found).
  FutureEither<CaseDetail> replyToCase(ReplyRequest request);
}
