import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/reply_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Loads the reply templates for invitation files, the purpose
/// `invitation_file_reply` (BRQ-13 S9 step 3). The client keeps the server's
/// order.
@lazySingleton
class ListInvitationFileTemplatesUseCase
    extends UseCase<List<ReplyTemplate>, NoParams> {
  ListInvitationFileTemplatesUseCase(this._repository);

  final ReplyRepository _repository;

  @override
  FutureEither<List<ReplyTemplate>> call(NoParams params) => _repository
      .listTemplates(purpose: ReplyTemplatePurpose.invitationFileReply);
}
