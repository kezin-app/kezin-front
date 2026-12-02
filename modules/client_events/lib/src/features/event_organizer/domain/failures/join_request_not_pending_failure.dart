import 'package:core/core.dart';

/// `JOIN_REQUEST_NOT_PENDING` or `JOIN_REQUEST_NOT_FOUND`: the request was
/// decided or withdrawn meanwhile; the list reloads.
final class JoinRequestNotPendingFailure extends Failure {
  const JoinRequestNotPendingFailure({required super.source, super.details});
}
