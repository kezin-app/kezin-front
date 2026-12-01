import 'package:equatable/equatable.dart';

/// The filters of the action log (`admin_audits_list_action_entries`): actor,
/// action, module, object, case, emergency session and time range (BRQ-13
/// R6, A17, AC13). Empty text means no filter.
final class ActionLogFilter extends Equatable {
  const ActionLogFilter({
    this.actorId = '',
    this.action = '',
    this.module = '',
    this.objectType = '',
    this.objectId = '',
    this.caseId = '',
    this.emergencyOnly = false,
    this.from,
    this.to,
  });

  static const none = ActionLogFilter();

  /// Identifiers are UUIDs.
  final String actorId;
  final String action;
  final String module;
  final String objectType;
  final String objectId;
  final String caseId;

  /// Only the actions of the emergency admin account.
  final bool emergencyOnly;

  /// Start of the first day, inclusive.
  final DateTime? from;

  /// End of the last day, inclusive.
  final DateTime? to;

  bool get isActive => this != none;

  @override
  List<Object?> get props => [
    actorId,
    action,
    module,
    objectType,
    objectId,
    caseId,
    emergencyOnly,
    from,
    to,
  ];
}
