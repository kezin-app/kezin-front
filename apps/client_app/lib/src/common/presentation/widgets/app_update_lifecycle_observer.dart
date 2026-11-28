import 'package:client_auth/client_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for the app-update check once after the first frame and each time
/// the app returns to the foreground (Story 101.8, D6); the use case reuses
/// an answer younger than 5 minutes.
class AppUpdateLifecycleObserver extends StatefulWidget {
  const AppUpdateLifecycleObserver({required this.child, super.key});

  final Widget child;

  @override
  State<AppUpdateLifecycleObserver> createState() =>
      _AppUpdateLifecycleObserverState();
}

class _AppUpdateLifecycleObserverState extends State<AppUpdateLifecycleObserver>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
      ..addObserver(this)
      ..addPostFrameCallback((_) {
        if (mounted) _add(const AppUpdateEvent.started());
      });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _add(const AppUpdateEvent.resumed());
    }
  }

  /// A callback may arrive after the bloc was closed (the app is being
  /// torn down); adding to a closed bloc throws.
  void _add(AppUpdateEvent event) {
    final bloc = context.read<AppUpdateBloc>();
    if (!bloc.isClosed) bloc.add(event);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
