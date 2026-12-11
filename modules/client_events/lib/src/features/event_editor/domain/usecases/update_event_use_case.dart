import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_update_result.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_draft_invalid_failure.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_edit_repository.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class UpdateEventParams extends Equatable {
  const UpdateEventParams({
    required this.eventId,
    required this.draft,
    required this.cityId,
    this.joinedCount = 0,
    this.now,
  });

  final String eventId;
  final EventDraft draft;
  final String? cityId;
  final int joinedCount;

  /// The instant "in the future" is measured against; the clock by default.
  final DateTime? now;

  @override
  List<Object?> get props => [eventId, draft, cityId, joinedCount, now];
}

/// Saves an edited event (BRQ-04 S2): the same rules as on creation first
/// (nothing is sent when a field is invalid), then `events_update_event`.
@lazySingleton
class UpdateEventUseCase extends UseCase<EventUpdateResult, UpdateEventParams> {
  UpdateEventUseCase(this._repository);

  final EventEditRepository _repository;

  @override
  FutureEither<EventUpdateResult> call(UpdateEventParams params) async {
    final issues = EventDraftRules.validate(
      params.draft,
      now: params.now ?? DateTime.now().toUtc(),
      joinedCount: params.joinedCount,
    );
    if (issues.isNotEmpty) {
      return Left(
        EventDraftInvalidFailure(issues: issues, source: '$runtimeType'),
      );
    }
    return _repository.update(
      params.eventId,
      params.draft,
      cityId: params.cityId,
    );
  }
}
