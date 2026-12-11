/// Paths of the pages that only the events module opens. The pages other
/// modules open are in `ClientEventsPaths` (shared).
abstract final class ClientEventsNavigationPaths {
  /// Root paths over the whole app (Story 105.2): the Event Location picker,
  /// the details of a catalog place and the address search.
  static const String eventPlacePicker = '/create-event/place';
  static const String eventPlaceDetail = '/create-event/place/detail';
  static const String eventAddressSearch = '/create-event/address';

  /// A root dialog route over the event page (Story 105.6).
  static const String eventCancel = '/event-cancel/:eventId';

  /// A root path: the organizer's participants screen (Story 105.8).
  static const String eventOrganizer = '/event-participants/:eventId';
}
