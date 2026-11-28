import 'package:client_app/src/common/presentation/widgets/app_update_lifecycle_observer.dart';
import 'package:client_auth/client_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Provides the [AppUpdateBloc] to the app and starts its checks: once
/// after the first frame and on every return to the foreground (Story
/// 101.8, D2, D6). The caller owns [bloc] and closes it.
class AppUpdateScope extends StatelessWidget {
  const AppUpdateScope({required this.bloc, required this.child, super.key});

  final AppUpdateBloc bloc;
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider<AppUpdateBloc>.value(
    value: bloc,
    child: AppUpdateLifecycleObserver(child: child),
  );
}
