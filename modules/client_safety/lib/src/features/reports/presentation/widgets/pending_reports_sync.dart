import 'dart:async';

import 'package:client_safety/gen/l10n/client_safety_localizations.dart';
import 'package:client_safety/src/features/reports/domain/usecases/flush_pending_reports_use_case.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// Sends the reports that waited for a network (BRQ-11 A4): once at start,
/// when the app returns to the foreground and every [interval] while it
/// runs, and shows one snackbar for each case number the server
/// acknowledged. A run does nothing while [signedIn] is false and never
/// overlaps another; a sign-in alone does not start one, the next trigger
/// serves the user. It draws only its [child]; the client app keeps it
/// inside the `MaterialApp.router` builder, so the snackbar of the root
/// messenger shows above every page.
///
/// Without the use case in the container (a test shell) it does nothing.
class PendingReportsSync extends StatefulWidget {
  const PendingReportsSync({
    required this.signedIn,
    required this.child,
    this.interval = const Duration(minutes: 1),
    super.key,
  });

  final bool signedIn;
  final Duration interval;
  final Widget child;

  @override
  State<PendingReportsSync> createState() => _PendingReportsSyncState();
}

class _PendingReportsSyncState extends State<PendingReportsSync>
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
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_flush());
  }

  Future<void> _flush() async {
    if (_running || !widget.signedIn) return;
    if (!sl.isRegistered<FlushPendingReportsUseCase>()) return;
    _running = true;
    try {
      final result = await sl<FlushPendingReportsUseCase>()(const NoParams());
      if (!mounted) return;
      result.fold((_) {}, (receipts) {
        for (final receipt in receipts) {
          KezinSnackbar.show(
            context,
            message: ClientSafetyLocalizations.of(
              context,
            ).reportQueuedSentSnackbar(receipt.caseNumber),
          );
        }
      });
    } on Object {
      // The queue stays; the next run tries again.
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
