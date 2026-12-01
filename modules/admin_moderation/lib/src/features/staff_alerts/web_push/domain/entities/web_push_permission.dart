/// What the browser says about notifications for this site (BRQ-13 A2).
enum WebPushPermission {
  /// The browser has no notifications or push (or this is not a browser).
  unsupported,

  /// The browser has not been asked yet.
  notAsked,

  granted,

  /// Blocked in the browser; only the browser settings can undo it.
  denied,
}
