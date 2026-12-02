abstract final class ClientEventsNavigationPaths {
  /// A root path: the page sits over the whole app and is opened by the
  /// `EventRouteContract` opener of the client app (Story 103.2, D5).
  static const String eventPage = '/event';

  /// A root path: the event form sits over the whole app (Story 105.1).
  static const String eventEditor = '/create-event';

  /// Root paths over the whole app (Story 105.2): the Event Location picker
  /// and the details of a catalog place.
  static const String eventPlacePicker = '/create-event/place';
  static const String eventPlaceDetail = '/create-event/place/detail';

  /// A root path: the private link screen sits over the whole app (Story
  /// 106.1).
  static const String privateLink = '/event/private-link';

  /// A root path: a private link page over the whole app (Story 106.3).
  static const String privateInvite = '/private-invite';

  /// A root dialog route over the event page (Story 105.6).
  static const String eventCancel = '/event/cancel';

  /// A root path: the organizer's participants screen (Story 105.8).
  static const String eventOrganizer = '/event/participants';

  /// A root path: "Invite" sits over the whole app (Story 106.4).
  static const String inviteUsers = '/event/invite';
}
