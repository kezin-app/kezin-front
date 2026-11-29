import 'package:admin_moderation/src/features/case/presentation/blocs/invitation_file/invitation_file_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/invitation_file_decision/invitation_file_decision_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/invitation_file_templates/invitation_file_templates_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/invitation_file_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// An invitation file (BRQ-13 S9), at `/home/moderation/files/:groupId`: the
/// sender, their invitation history and earlier restrictions, every report
/// with its own deadline and the one decision that answers every reporter.
@RoutePage()
class AdminInvitationFileScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const AdminInvitationFileScreen({
    @PathParam('groupId') required this.groupId,
    super.key,
  });

  final String groupId;

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            sl<InvitationFileBloc>()..add(InvitationFileStartedEvent(groupId)),
      ),
      BlocProvider(create: (context) => sl<InvitationFileDecisionBloc>()),
      BlocProvider(create: (context) => sl<InvitationFileTemplatesBloc>()),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => const InvitationFileView();
}
