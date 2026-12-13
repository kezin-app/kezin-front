import 'package:admin_moderation/src/common/presentation/widgets/reload_on_return.dart';
import 'package:admin_moderation/src/features/queue/presentation/blocs/case_search/case_search_bloc.dart';
import 'package:admin_moderation/src/features/queue/presentation/blocs/queue/queue_bloc.dart';
import 'package:admin_moderation/src/features/queue/presentation/widgets/queue_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The moderation queue (BRQ-13 S1), the `moderation` section of the shell.
@RoutePage()
class AdminQueueScreen extends StatelessWidget implements AutoRouteWrapper {
  const AdminQueueScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) => sl<QueueBloc>()..add(const QueueStartedEvent()),
      ),
      BlocProvider(create: (context) => sl<CaseSearchBloc>()),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => ReloadOnReturn(
    onReturn: () => context.read<QueueBloc>().add(const QueueRefreshedEvent()),
    child: const QueueView(),
  );
}
