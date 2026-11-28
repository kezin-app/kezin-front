import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

/// What applying an action left behind: the action the server wrote, the
/// case as the server has it now (null when the reload failed, so the
/// screen reloads it) and, in the P19 flow, the failure of the second call
/// (the first one stays applied).
final class AppliedAction extends Equatable {
  const AppliedAction({
    required this.action,
    this.detail,
    this.followUpFailure,
  });

  final CaseAction action;
  final CaseDetail? detail;
  final Failure? followUpFailure;

  @override
  List<Object?> get props => [action, detail, followUpFailure];
}
