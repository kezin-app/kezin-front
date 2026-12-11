import 'package:client_events/src/common/event_view/domain/entities/event_organizer_info.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_review.dart';
import 'package:equatable/equatable.dart';
import 'package:shared/shared.dart';

/// What the editor needs when it opens (BRQ-04 S1, S2, S6): the values it
/// shows, what the rules say about them, the categories to choose from and
/// the Organizer row. Categories that cannot be loaded come back empty with
/// [categoriesFailed] set; the Organizer row is left out when it cannot be
/// read. Neither failure loses the Draft.
class EventEditorStart extends Equatable {
  const EventEditorStart({
    required this.draft,
    required this.review,
    this.keptDraft,
    this.categories = const [],
    this.categoriesFailed = false,
    this.offline = false,
    this.author,
    this.cityId,
    this.joinedCount = 0,
  });

  /// A new event with its defaults (create), the event's values (edit) or
  /// the copy (duplicate).
  final EventDraft draft;
  final EventDraftReview review;

  /// The Draft kept on the device, offered before a new event starts
  /// (AC22); null when there is none.
  final EventDraft? keptDraft;
  final List<CatalogCategory> categories;
  final bool categoriesFailed;

  /// The catalog could not be reached for want of a network (A21).
  final bool offline;
  final EventOrganizerInfo? author;

  /// Edit: the city the update must repeat and how many people joined.
  final String? cityId;
  final int joinedCount;

  @override
  List<Object?> get props => [
    draft,
    review,
    keptDraft,
    categories,
    categoriesFailed,
    offline,
    author,
    cityId,
    joinedCount,
  ];
}
