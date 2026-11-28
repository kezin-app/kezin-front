import 'package:admin_moderation/src/features/case/domain/entities/automated_decision.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/automated_decision_repository.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ListAutomatedDecisionsParams extends Equatable {
  const ListAutomatedDecisionsParams(this.userId);

  final String userId;

  @override
  List<Object?> get props => [userId];
}

/// Loads the automated decisions of a user (Approval-only joining,
/// invitation cooldown, auto-hide) for the case page (BRQ-11 S4; BRQ-13 S3
/// step 2). Every staff role may read them (Support included); lifting one
/// is an action of `ApplyActionUseCase`.
@lazySingleton
class ListAutomatedDecisionsUseCase
    extends UseCase<List<AutomatedDecision>, ListAutomatedDecisionsParams> {
  ListAutomatedDecisionsUseCase(this._repository);

  final AutomatedDecisionRepository _repository;

  @override
  FutureEither<List<AutomatedDecision>> call(
    ListAutomatedDecisionsParams params,
  ) => _repository.listForUser(params.userId);
}
