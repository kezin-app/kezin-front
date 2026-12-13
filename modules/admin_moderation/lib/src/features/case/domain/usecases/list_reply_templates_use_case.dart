import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/reply_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Loads the reporter reply templates a case of one kind can be answered
/// with (BRQ-13 S1 step 5). The client keeps the server's order.
@lazySingleton
class ListReplyTemplatesUseCase
    extends UseCase<List<ReplyTemplate>, ReportCaseKind> {
  ListReplyTemplatesUseCase(this._repository);

  final ReplyRepository _repository;

  @override
  FutureEither<List<ReplyTemplate>> call(ReportCaseKind params) =>
      _repository.listTemplates(caseKind: params);
}
