import 'package:client_auth/src/features/app_update/presentation/blocs/maintenance/maintenance_bloc.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Provides the [MaintenanceBloc] and feeds it: a check after the first
/// frame and on every return to the foreground, and the service-unavailable
/// signal of the API layer (Story 101.9, D4). The caller owns [bloc] and
/// closes it.
class MaintenanceScope extends StatefulWidget {
  const MaintenanceScope({
    required this.bloc,
    required this.apiClientFactory,
    required this.child,
    super.key,
  });

  final MaintenanceBloc bloc;
  final ApiClientFactory apiClientFactory;
  final Widget child;

  @override
  State<MaintenanceScope> createState() => _MaintenanceScopeState();
}

class _MaintenanceScopeState extends State<MaintenanceScope>
    with WidgetsBindingObserver {
  void _onUnavailable() => _add(const MaintenanceEvent.serviceUnavailable());

  @override
  void initState() {
    super.initState();
    widget.apiClientFactory.registerServiceUnavailableHandler(_onUnavailable);
    WidgetsBinding.instance
      ..addObserver(this)
      ..addPostFrameCallback((_) {
        if (mounted) _add(const MaintenanceEvent.started());
      });
  }

  @override
  void dispose() {
    widget.apiClientFactory.unregisterServiceUnavailableHandler(_onUnavailable);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _add(const MaintenanceEvent.resumed());
    }
  }

  /// A callback may arrive after the bloc was closed.
  void _add(MaintenanceEvent event) {
    if (!widget.bloc.isClosed) widget.bloc.add(event);
  }

  @override
  Widget build(BuildContext context) => BlocProvider<MaintenanceBloc>.value(
    value: widget.bloc,
    child: widget.child,
  );
}
