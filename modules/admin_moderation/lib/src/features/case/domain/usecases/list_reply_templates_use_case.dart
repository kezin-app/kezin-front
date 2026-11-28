import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/reply_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Loads the reply templates for reporters (BRQ-13 S1 step 5). The client
/// keeps the server's order.
@lazySingleton
class ListReplyTemplatesUseCase extends UseCase<List<ReplyTemplate>, NoParams> {
  ListReplyTemplatesUseCase(this._repository);

  final ReplyRepository _repository;

  @override
  FutureEither<List<ReplyTemplate>> call(NoParams params) =>
      _repository.listTemplates();
}
