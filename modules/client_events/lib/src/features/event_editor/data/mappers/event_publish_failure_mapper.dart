import 'package:client_events/src/features/event_editor/domain/failures/event_content_prohibited_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_invalid_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/organizing_restricted_failure.dart';
import 'package:core/core.dart';

/// Maps the backend failures of a publication to their typed failures by
/// `details.error_code` (never by message text). Any other code, and every
/// transport failure, stays as it is.
extension EventPublishFailureMapper on Failure {
  Failure toPublishFailure() {
    final failure = this;
    final details = failure.details;
    if (failure is! BackendFailure || details == null) return failure;
    return switch (details.errorCode) {
      'ORGANIZING_RESTRICTED' => OrganizingRestrictedFailure(
        source: source,
        details: details,
        reason: details.statusReason,
        appealCaseId: details.appealCaseId,
      ),
      'EVENT_CONTENT_PROHIBITED' => EventContentProhibitedFailure(
        source: source,
        details: details,
      ),
      'EVENT_PHOTO_INVALID' => EventPhotoInvalidFailure(
        source: source,
        details: details,
      ),
      _ => failure,
    };
  }
}
