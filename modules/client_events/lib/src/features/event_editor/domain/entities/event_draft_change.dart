import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_review.dart';
import 'package:equatable/equatable.dart';

/// A changed Draft after the rules were applied to it (A5) and what they say
/// about it.
class EventDraftChange extends Equatable {
  const EventDraftChange({required this.draft, required this.review});

  final EventDraft draft;
  final EventDraftReview review;

  @override
  List<Object?> get props => [draft, review];
}
