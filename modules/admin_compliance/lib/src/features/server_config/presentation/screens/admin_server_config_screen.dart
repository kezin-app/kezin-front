import 'package:admin_compliance/src/features/server_config/presentation/blocs/calendar/calendar_bloc.dart';
import 'package:admin_compliance/src/features/server_config/presentation/blocs/parameters/parameters_bloc.dart';
import 'package:admin_compliance/src/features/server_config/presentation/blocs/server_config_actions/calendar_day_save_bloc.dart';
import 'package:admin_compliance/src/features/server_config/presentation/blocs/server_config_actions/parameter_save_bloc.dart';
import 'package:admin_compliance/src/features/server_config/presentation/widgets/server_config_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The server parameters and the working-day calendar (BRQ-04 A14; BRQ-13 R2,
/// R3, AC2), at `/home/compliance/server-config`. Super admin and admin
/// change them; the other roles read.
@RoutePage()
class AdminServerConfigScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const AdminServerConfigScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            sl<ParametersBloc>()..add(const ParametersStartedEvent()),
      ),
      BlocProvider(
        create: (context) =>
            sl<CalendarBloc>()..add(const CalendarStartedEvent()),
      ),
      BlocProvider(create: (context) => sl<ParameterSaveBloc>()),
      BlocProvider(create: (context) => sl<CalendarDaySaveBloc>()),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => const ServerConfigView();
}
