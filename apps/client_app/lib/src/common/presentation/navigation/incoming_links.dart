import 'package:client_app/src/common/presentation/navigation/link_router.dart';
import 'package:shared/shared.dart';

/// Receives the links the platform delivers and opens them once the app is
/// ready (Story 103.8): a link of a cold start arrives before the user is
/// known, so it is held and opened after [markReady]; a later link replaces
/// a held one. A link is opened at most once and a failure never reaches
/// the router. The screen of a tapped push (Story 110.2) goes the same way
/// through [open].
class IncomingLinks {
  IncomingLinks({
    required this._router,
    required this._open,
    this._onError,
  });

  final LinkRouter _router;
  final void Function(ClientRouteContract contract) _open;
  final void Function(Object error, StackTrace stackTrace)? _onError;

  bool _ready = false;
  ClientRouteContract? _held;

  /// Called for every URI the platform hands to the router; returns [uri]
  /// unchanged (the router decides what to do with it).
  Uri observe(Uri uri) {
    try {
      final contract = _router.resolve(uri);
      if (contract != null) {
        if (_ready) {
          _open(contract);
        } else {
          _held = contract;
        }
      }
    } on Object catch (error, stackTrace) {
      _onError?.call(error, stackTrace);
    }
    return uri;
  }

  /// Opens [contract] now, or holds it until [markReady] (a push that
  /// started the app).
  void open(ClientRouteContract contract) {
    if (!_ready) {
      _held = contract;
      return;
    }
    try {
      _open(contract);
    } on Object catch (error, stackTrace) {
      _onError?.call(error, stackTrace);
    }
  }

  /// The user is settled and the navigator exists: opens the held link.
  void markReady() {
    _ready = true;
    final held = _held;
    _held = null;
    if (held == null) return;
    try {
      _open(held);
    } on Object catch (error, stackTrace) {
      _onError?.call(error, stackTrace);
    }
  }
}
