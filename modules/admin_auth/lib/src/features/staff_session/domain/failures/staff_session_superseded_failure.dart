import 'package:core/core.dart';

/// A refresh finished after the session had been dropped (sign-out or end);
/// its result is discarded and no end reason is recorded.
final class StaffSessionSupersededFailure extends Failure {
  const StaffSessionSupersededFailure({required super.source, super.details});
}
