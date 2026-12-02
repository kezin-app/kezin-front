import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:core/core.dart';

/// The Draft does not pass the rules; the form shows every error (BRQ-04
/// A2). Nothing was sent.
final class EventDraftInvalidFailure extends Failure {
  const EventDraftInvalidFailure({required this.issues, required super.source});

  final Map<EventDraftField, EventDraftIssue> issues;
}
