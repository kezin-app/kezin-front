import 'package:core/core.dart';

/// The person backed out of the phone check or the acknowledgment
/// (BRQ-01 A21): the event is not published and the Draft stays.
final class PublishDeclinedFailure extends Failure {
  const PublishDeclinedFailure({required super.source});
}
