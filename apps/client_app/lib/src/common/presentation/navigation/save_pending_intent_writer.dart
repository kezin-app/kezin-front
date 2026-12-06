import 'dart:async';

import 'package:shared/shared.dart';

/// Writes a guest's pending intent before the sign-in flow opens.
///
/// A save that takes longer than [timeout] or fails does not hold the flow
/// back (the failure is reported through [onError]); a second write while one
/// runs is ignored (BRQ-01 R4, S2; Story 101.7, D3).
class SavePendingIntentWriter implements PendingIntentWriter {
  SavePendingIntentWriter({
    required this._save,
    this.onError,
    this.timeout = const Duration(seconds: 2),
  });

  final Future<void> Function(PendingIntent intent) _save;
  final void Function(Object error, StackTrace stackTrace)? onError;
  final Duration timeout;

  bool _saving = false;

  @override
  Future<void> write(PendingIntent intent) async {
    if (_saving) return;
    _saving = true;
    try {
      await _save(intent).timeout(timeout);
    } on Object catch (error, stackTrace) {
      onError?.call(error, stackTrace);
    } finally {
      _saving = false;
    }
  }
}
