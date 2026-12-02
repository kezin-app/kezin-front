import 'dart:async';

import 'package:flutter/widgets.dart';

/// Sends the reports that waited for a network (BRQ-11 A4): once at start,
/// when the app returns to the foreground and every [interval] while it
/// runs. A run does nothing for a guest ([isSignedIn]) and never overlaps
/// another; [onSent] receives the case numbers the server acknowledged.
class ReportOutbox with WidgetsBindingObserver {
  ReportOutbox({
    required this.flush,
    required this.isSignedIn,
    required this.onSent,
    this.interval = const Duration(minutes: 1),
  });

  /// Sends the queue and returns the case numbers of the received reports.
  final Future<List<String>> Function() flush;
  final bool Function() isSignedIn;
  final void Function(List<String> caseNumbers) onSent;
  final Duration interval;

  Timer? _timer;
  var _running = false;

  void start() {
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(interval, (_) => unawaited(run()));
    unawaited(run());
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(run());
  }

  Future<void> run() async {
    if (_running || !isSignedIn()) return;
    _running = true;
    try {
      final sent = await flush();
      if (sent.isNotEmpty) onSent(sent);
    } on Object {
      // The queue stays; the next run tries again.
    } finally {
      _running = false;
    }
  }
}
