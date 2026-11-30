import 'dart:async';

import 'package:admin_moderation/src/features/staff_alerts/presentation/blocs/staff_alerts_badge/staff_alerts_badge_bloc.dart';
import 'package:core/core.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

/// Keeps the unread alert count on the moderation item of the sidebar (BRQ-13
/// A2): it asks for the count when the staff member signs in, whenever
/// [refreshKey] changes (the shell passes where the user is, so each
/// navigation refreshes) and every [interval] while the browser tab is
/// visible. It shows [child] unchanged and sets the count in the
/// [AdminSectionBadges] above it.
class StaffAlertsBadgeSync extends StatefulWidget {
  const StaffAlertsBadgeSync({
    required this.child,
    super.key,
    this.refreshKey,
    this.interval = defaultInterval,
    this.bloc,
  });

  /// How often the count is asked for while the tab is visible.
  static const defaultInterval = Duration(seconds: 60);

  final Widget child;
  final Object? refreshKey;
  final Duration interval;

  /// A bloc to use instead of the one of the service locator (tests).
  final StaffAlertsBadgeBloc? bloc;

  @override
  State<StaffAlertsBadgeSync> createState() => _StaffAlertsBadgeSyncState();
}

class _StaffAlertsBadgeSyncState extends State<StaffAlertsBadgeSync>
    with WidgetsBindingObserver {
  late final StaffAlertsBadgeBloc _bloc =
      widget.bloc ?? sl<StaffAlertsBadgeBloc>();
  Timer? _timer;

  bool get _visible {
    final lifecycle = SchedulerBinding.instance.lifecycleState;
    return lifecycle == null || lifecycle == AppLifecycleState.resumed;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
    if (_visible) _start();
  }

  @override
  void didUpdateWidget(StaffAlertsBadgeSync oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshKey != widget.refreshKey) _refresh();
    if (oldWidget.interval != widget.interval && _timer != null) _start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refresh();
      _start();
    } else {
      _stop();
    }
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(widget.interval, (_) => _refresh());
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _refresh() => _bloc.add(const StaffAlertsBadgeRefreshedEvent());

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    if (widget.bloc == null) unawaited(_bloc.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<StaffAlertsBadgeBloc, StaffAlertsBadgeState>(
        bloc: _bloc,
        listener: (context, state) => context
            .read<AdminSectionBadges>()
            .setCount(AdminSection.moderation, state.count),
        child: widget.child,
      );
}
