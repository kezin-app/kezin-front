import 'package:client_events/src/features/event_editor/domain/failures/event_capacity_below_participants_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_content_prohibited_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_not_editable_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_invalid_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_restriction_after_join_failure.dart';
import 'package:core/core.dart';

/// Maps the backend failures of an edit to typed failures by
/// `details.error_code`; any other code stays as it is.
extension EventEditFailureMapper on Failure {
  Failure toEditFailure() {
    final failure = this;
    final details = failure.details;
    if (failure is! BackendFailure || details == null) return failure;
    return switch (details.errorCode) {
      'EVENT_CAPACITY_BELOW_PARTICIPANTS' =>
        EventCapacityBelowParticipantsFailure(
          source: source,
          details: details,
        ),
      'EVENT_RESTRICTION_AFTER_JOIN' => EventRestrictionAfterJoinFailure(
        source: source,
        details: details,
      ),
      'EVENT_NOT_EDITABLE' ||
      'EVENT_ALREADY_STARTED' => EventNotEditableFailure(
        source: source,
        details: details,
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
