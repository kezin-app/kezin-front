import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/action_repository.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class GetAppealedActionParams extends Equatable {
  const GetAppealedActionParams(this.actionId);

  final String actionId;

  @override
  List<Object?> get props => [actionId];
}

/// The moderation action an appeal contests, so the moderator sees what is
/// appealed before deciding (BRQ-13 S1 step 3, A4).
@lazySingleton
class GetAppealedActionUseCase
    extends UseCase<CaseAction, GetAppealedActionParams> {
  GetAppealedActionUseCase(this._repository);

  final ActionRepository _repository;

  @override
  FutureEither<CaseAction> call(GetAppealedActionParams params) =>
      _repository.getAction(params.actionId);
}
