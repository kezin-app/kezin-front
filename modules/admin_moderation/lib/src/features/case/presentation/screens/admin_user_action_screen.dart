import 'package:admin_moderation/src/features/case/presentation/blocs/case_action/case_action_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/user_action_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The step between the profile of a user and the case of an action (BRQ-13
/// S3 step 2; user decision 2026-11-27, Q12; D-21), at
/// `/home/moderation/user-action/:userId`: the action dialog, and once an
/// action is confirmed the `staff_report` case it was applied on.
@RoutePage()
class AdminUserActionScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const AdminUserActionScreen({
    @PathParam('userId') required this.userId,
    super.key,
  });

  final String userId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => sl<CaseActionBloc>(),
    child: this,
  );

  @override
  Widget build(BuildContext context) => UserActionView(userId: userId);
}
