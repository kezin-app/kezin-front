import 'package:core/core.dart';

/// `EVENT_FULL` (409): no seat is free, so nobody can be promoted (BRQ-05 R2).
final class WaitlistEventFullFailure extends Failure {
  const WaitlistEventFullFailure({required super.source, super.details});
}
