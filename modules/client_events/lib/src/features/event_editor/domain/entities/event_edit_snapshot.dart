import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:equatable/equatable.dart';

/// A published event as the form edits it (BRQ-04 S2): its values as a
/// [EventDraft] (a type that cannot change after publication), the city the
/// update must repeat, and how many people joined.
class EventEditSnapshot extends Equatable {
  const EventEditSnapshot({
    required this.draft,
    required this.cityId,
    this.joinedCount = 0,
  });

  final EventDraft draft;
  final String? cityId;
  final int joinedCount;

  EventEditSnapshot copyWith({EventDraft? draft}) => EventEditSnapshot(
    draft: draft ?? this.draft,
    cityId: cityId,
    joinedCount: joinedCount,
  );

  @override
  List<Object?> get props => [draft, cityId, joinedCount];
}
