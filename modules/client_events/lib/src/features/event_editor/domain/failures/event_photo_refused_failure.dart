import 'package:client_events/src/features/event_editor/domain/entities/photo_refusal.dart';
import 'package:core/core.dart';

/// A photo was refused, by the client limits or by the server's content
/// check (BRQ-04 R7, A17); [reason] says why.
final class EventPhotoRefusedFailure extends Failure {
  const EventPhotoRefusedFailure({
    required this.reason,
    required super.source,
    super.details,
  });

  final PhotoRefusal reason;
}
