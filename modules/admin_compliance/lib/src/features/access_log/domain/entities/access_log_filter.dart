import 'package:admin_compliance/src/features/access_log/domain/entities/access_log_entry.dart';
import 'package:equatable/equatable.dart';

/// The filters of the access log (`admin_audits_list_access_entries`): actor,
/// object, kind and time range (BRQ-13 R7). Empty text means no filter.
final class AccessLogFilter extends Equatable {
  const AccessLogFilter({
    this.actorId = '',
    this.objectType = '',
    this.objectId = '',
    this.kind,
    this.from,
    this.to,
  });

  static const none = AccessLogFilter();

  final String actorId;
  final String objectType;
  final String objectId;
  final AccessKind? kind;

  /// Start of the first day, inclusive.
  final DateTime? from;

  /// End of the last day, inclusive.
  final DateTime? to;

  bool get isActive => this != none;

  @override
  List<Object?> get props => [actorId, objectType, objectId, kind, from, to];
}
