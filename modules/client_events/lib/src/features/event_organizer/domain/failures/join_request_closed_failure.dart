import 'package:core/core.dart';

/// `EVENT_ALREADY_STARTED` or `EVENT_NOT_JOINABLE`: the event started or was
/// cancelled, so no request can be decided any more (BRQ-05 A7).
final class JoinRequestClosedFailure extends Failure {
  const JoinRequestClosedFailure({required super.source, super.details});
}
