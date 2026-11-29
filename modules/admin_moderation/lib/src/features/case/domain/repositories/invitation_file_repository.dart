import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';
import 'package:core/core.dart';

abstract class InvitationFileRepository {
  /// `admin_reports_get_invitation_file`: the file of one sender. Fails with
  /// a core `Failure`; `ADMIN_REPORT_FILE_NOT_FOUND` says the file is gone.
  FutureEither<InvitationFile> getFile(String groupId);

  /// `admin_reports_resolve_invitation_file`: decides the file once and
  /// answers every reporter; answers with the file as the server has it now.
  /// The server's `details.error_code` says why it failed (already decided,
  /// rule required, duration invalid, file not found).
  FutureEither<InvitationFile> resolve(InvitationFileResolution resolution);
}
