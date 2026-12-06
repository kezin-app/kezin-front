import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Opens the creation form with a copy of the author's own event [eventId]
/// (BRQ-04 S6, AC14): everything but the dates, participants, chat and
/// records. The events module owns the form; the client app registers the
/// opener, which knows the signed-in user the Draft belongs to.
class DuplicateEventRouteContract extends ClientRouteContract {
  const DuplicateEventRouteContract(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}
