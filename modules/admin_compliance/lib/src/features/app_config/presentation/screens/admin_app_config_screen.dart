import 'package:admin_compliance/src/features/app_config/presentation/blocs/app_config_actions/app_version_save_bloc.dart';
import 'package:admin_compliance/src/features/app_config/presentation/blocs/app_versions/app_versions_bloc.dart';
import 'package:admin_compliance/src/features/app_config/presentation/widgets/app_config_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The app versions (BRQ-01 S9, R15), at `/home/compliance/app-config`: the
/// latest and minimum version per platform. Super admin and admin change
/// them; the other roles read.
@RoutePage()
class AdminAppConfigScreen extends StatelessWidget implements AutoRouteWrapper {
  const AdminAppConfigScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            sl<AppVersionsBloc>()..add(const AppVersionsStartedEvent()),
      ),
      BlocProvider(create: (context) => sl<AppVersionSaveBloc>()),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => const AppConfigView();
}
