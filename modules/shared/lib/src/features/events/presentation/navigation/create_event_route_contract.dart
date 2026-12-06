import 'package:shared/src/common/navigation/client_route_contract.dart';

/// Opens the event creation form for the signed-in user (BRQ-04 S1, R16,
/// A1): ⊕ of the main navigation, "Create an event" in the empty states of
/// the feed and "Create an event here" on a place. [placeId] is the catalog
/// place the event starts at, when the entry comes from a place.
///
/// The events module owns the form; the client app registers the opener
/// and the `create_event` pending action (`PendingAction.createEventType`),
/// so a guest meets the auth wall first. Until the opener is registered
/// `ClientRouteRegistry.canOpen` is false and the entries stay hidden.
class CreateEventRouteContract extends ClientRouteContract {
  const CreateEventRouteContract({this.placeId});

  final String? placeId;

  @override
  List<Object?> get props => [placeId];
}
