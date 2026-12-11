import 'package:client_auth/src/features/app_update/presentation/blocs/app_update/app_update_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Provides the [AppUpdateBloc] to the app and asks for the app-update
/// check once after the first frame and each time the app returns to the
/// foreground (Story 101.8, D2, D6); the use case reuses an answer younger
/// than 5 minutes. The caller owns [bloc] and closes it.
class AppUpdateScope extends StatefulWidget {
  const AppUpdateScope({required this.bloc, required this.child, super.key});

  final AppUpdateBloc bloc;
  final Widget child;

  @override
  State<AppUpdateScope> createState() => _AppUpdateScopeState();
}

class _AppUpdateScopeState extends State<AppUpdateScope>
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
    if (!widget.bloc.isClosed) widget.bloc.add(event);
  }

  @override
  Widget build(BuildContext context) => BlocProvider<AppUpdateBloc>.value(
    value: widget.bloc,
    child: widget.child,
  );
}
