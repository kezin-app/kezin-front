import 'package:admin_moderation/src/common/domain/entities/case_registration.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/common/domain/usecases/register_case_use_case.dart';
import 'package:admin_moderation/src/features/case/domain/entities/action_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/user_action_outcome.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/apply_action_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ApplyUserActionParams extends Equatable {
  const ApplyUserActionParams({
    required this.userId,
    required this.request,
    required this.caseDescription,
    this.caseId,
  });

  final String userId;

  /// The action the moderator confirmed, not tied to a case yet.
  final ActionRequest request;

  /// The description of the staff case that is registered for it.
  final String caseDescription;

  /// The case an earlier, failed attempt already registered: it is used
  /// again instead of a second one.
  final String? caseId;

  ApplyUserActionParams forCase(String? caseId) => ApplyUserActionParams(
    userId: userId,
    request: request,
    caseDescription: caseDescription,
    caseId: caseId,
  );

  @override
  List<Object?> get props => [userId, request, caseDescription, caseId];
}

/// Applies an action staff started from a user's profile (BRQ-13 S3 step 2,
/// Q12, D-21): only now, once it is confirmed, is the `staff_report` case
/// registered (category R16), and the action is applied on it. An action the
/// form would refuse registers nothing. Fails only when no case exists; a
/// failure after the registration comes back in the outcome with the case.
@lazySingleton
class ApplyUserActionUseCase
    extends UseCase<UserActionOutcome, ApplyUserActionParams> {
  ApplyUserActionUseCase(this._registerCase, this._applyAction);

  final RegisterCaseUseCase _registerCase;
  final ApplyActionUseCase _applyAction;

  @override
  FutureEither<UserActionOutcome> call(ApplyUserActionParams params) async {
    final refused = _applyAction.refusalOf(
      params.request,
      '$runtimeType.call',
    );
    if (refused != null) return Left(refused);
    final existing = params.caseId;
    if (existing != null) return Right(await _apply(existing, params.request));
    final registered = await _registerCase(
      CaseRegistration(
        kind: CaseRegistrationKind.staffReport,
        targetType: ReportTargetType.user,
        targetId: params.userId,
        categoryCode: 'R16',
        description: params.caseDescription,
      ),
    );
    return registered.fold(
      (failure) => Future.value(Left(failure)),
      (created) async => Right(await _apply(created.caseId, params.request)),
    );
  }

  Future<UserActionOutcome> _apply(
    String caseId,
    ActionRequest request,
  ) async {
    final result = await _applyAction(
      ApplyActionParams(request: request.forCase(caseId)),
    );
    return result.fold(
      (failure) => UserActionOutcome(caseId: caseId, failure: failure),
      (applied) => UserActionOutcome(caseId: caseId, applied: applied),
    );
  }
}
