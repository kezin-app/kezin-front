abstract final class ClientEventsNavigationPaths {
  /// A root path: the page sits over the whole app and is opened by the
  /// `EventRouteContract` opener of the client app (Story 103.2, D5).
  static const String eventPage = '/event';

  /// A root path: the event form sits over the whole app (Story 105.1).
  static const String eventEditor = '/create-event';
}
