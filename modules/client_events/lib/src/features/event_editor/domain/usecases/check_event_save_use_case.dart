import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_save_check.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_draft_invalid_failure.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class CheckEventSaveParams extends Equatable {
  const CheckEventSaveParams({
    required this.draft,
    required this.original,
    required this.joinedCount,
    this.now,
  });

  final EventDraft draft;
  final EventDraft original;
  final int joinedCount;
  final DateTime? now;

  @override
  List<Object?> get props => [draft, original, joinedCount, now];
}

/// "Save" on an edited event (BRQ-04 S2): the rules first, with the capacity
/// floor of the people who joined (A9, AC6); then what the Organizer must
/// confirm, a change of date, time or place (R8, AC5) and an edit less than
/// two hours before the start (A8). Nothing is sent here.
@lazySingleton
class CheckEventSaveUseCase
    extends UseCase<EventSaveCheck, CheckEventSaveParams> {
  CheckEventSaveUseCase();

  @override
  FutureEither<EventSaveCheck> call(CheckEventSaveParams params) async {
    final now = params.now ?? DateTime.now().toUtc();
    final issues = EventDraftRules.validate(
      params.draft,
      now: now,
      joinedCount: params.joinedCount,
    );
    if (issues.isNotEmpty) {
      return Left(
        EventDraftInvalidFailure(issues: issues, source: '$runtimeType'),
      );
    }
    return Right(
      EventSaveCheck(
        notifiesParticipants: EventDraftRules.changesScheduleOrPlace(
          params.original,
          params.draft,
        ),
        withinTwoHours: EventDraftRules.isLateEdit(
          params.original,
          now: now,
          joinedCount: params.joinedCount,
        ),
        joinedCount: params.joinedCount,
      ),
    );
  }
}
