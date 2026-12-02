abstract final class ClientAttendanceNavigationPaths {
  /// A root path: the QR screen sits over the whole app and is opened by the
  /// `EventQrRouteContract` opener of the client app (Story 108.1).
  static const String eventQr = '/event-qr';

  /// A root path: the scanner sits over the whole app and is opened by the
  /// `EventScannerRouteContract` opener of the client app (Story 108.2).
  static const String scanner = '/event-scanner';
}
