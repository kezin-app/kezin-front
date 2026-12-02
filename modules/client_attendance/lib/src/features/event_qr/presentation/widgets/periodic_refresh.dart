import 'dart:async';

import 'package:flutter/widgets.dart';

/// Calls [onTick] every [interval] while it is in the tree (the counter of
/// the QR screen updates while the screen is open, BRQ-06 S1 step 3).
class PeriodicRefresh extends StatefulWidget {
  const PeriodicRefresh({
    required this.onTick,
    required this.child,
    this.interval = const Duration(seconds: 10),
    super.key,
  });

  final VoidCallback onTick;
  final Duration interval;
  final Widget child;

  @override
  State<PeriodicRefresh> createState() => _PeriodicRefreshState();
}

class _PeriodicRefreshState extends State<PeriodicRefresh> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.interval, (_) => widget.onTick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
