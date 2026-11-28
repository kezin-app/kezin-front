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
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => sl<QueueBloc>()..add(const QueueStartedEvent()),
    child: this,
  );

  @override
  Widget build(BuildContext context) => const QueueView();
}
