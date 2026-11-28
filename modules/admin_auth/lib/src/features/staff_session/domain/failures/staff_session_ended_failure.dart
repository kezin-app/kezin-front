import 'package:admin_auth/src/common/domain/entities/staff_session_end_reason.dart';
import 'package:core/core.dart';

/// The server ended the session ([reason]); the staff member signs in again.
final class StaffSessionEndedFailure extends Failure {
  const StaffSessionEndedFailure({
    required super.source,
    required this.reason,
    super.details,
  });

  final StaffSessionEndReason reason;

  @override
  List<Object?> get props => [...super.props, reason];
}
