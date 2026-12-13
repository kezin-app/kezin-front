import 'package:admin_moderation/src/features/case/domain/entities/applied_action.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

/// What confirming an action on a user left behind once its case exists:
/// the applied action, or why it was not applied.
final class UserActionOutcome extends Equatable {
  const UserActionOutcome({required this.caseId, this.applied, this.failure});

  /// The staff case registered for the action.
  final String caseId;
  final AppliedAction? applied;
  final Failure? failure;

  @override
  List<Object?> get props => [caseId, applied, failure];
}
