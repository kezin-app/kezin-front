import 'dart:async';

import 'package:client_attendance/src/features/scanner/domain/usecases/flush_pending_scans_use_case.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// Sends the signed-in user's queued scans (BRQ-06 A5, AC4, NFR-04): when the
/// app starts, when it comes back to the foreground and every [interval]
/// while it is open. It draws only its [child] and sends nothing while
/// [userId] is null (nobody is signed in); the client app keeps it above the
/// screens at all times, so the navigator is never rebuilt.
class PendingScanSync extends StatefulWidget {
  const PendingScanSync({
    required this.userId,
    required this.child,
    this.interval = const Duration(seconds: 30),
    super.key,
  });

  final String? userId;
  final Duration interval;
  final Widget child;

  @override
  State<PendingScanSync> createState() => _PendingScanSyncState();
}

class _PendingScanSyncState extends State<PendingScanSync>
    with WidgetsBindingObserver {
  Timer? _timer;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(widget.interval, (_) => unawaited(_flush()));
    unawaited(_flush());
  }

  @override
  void didUpdateWidget(PendingScanSync oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId) unawaited(_flush());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_flush());
  }

  Future<void> _flush() async {
    final userId = widget.userId;
    if (userId == null || _running) return;
    _running = true;
    try {
      await context.di<FlushPendingScansUseCase>()(
        FlushPendingScansParams(userId),
      );
    } on Object {
      // A queue that cannot be read or sent is tried again on the next tick.
    } finally {
      _running = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
