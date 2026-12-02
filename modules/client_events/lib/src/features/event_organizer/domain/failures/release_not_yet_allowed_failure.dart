import 'package:core/core.dart';

/// `RELEASE_NOT_YET_ALLOWED` (409): releasing opens at start − 2 h
/// (BRQ-05 S4 step 3, R8).
final class ReleaseNotYetAllowedFailure extends Failure {
  const ReleaseNotYetAllowedFailure({required super.source, super.details});
}
