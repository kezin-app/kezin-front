import 'dart:async';

import 'package:admin_moderation/src/common/config/router/admin_moderation_router.dart';
import 'package:admin_moderation/src/features/queue/presentation/blocs/case_registration/case_registration_bloc.dart';
import 'package:admin_moderation/src/features/queue/presentation/widgets/user_action_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The step between the profile of a user and the action dialog (BRQ-13 S3
/// step 2; user decision 2026-11-27, Q12; D-21), at
/// `/home/moderation/user-action/:userId`: a `staff_report` case on the user
/// is registered in the background and the screen is replaced by that case
/// with the action dialog opening on it.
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
    create: (context) => sl<CaseRegistrationBloc>(),
    child: this,
  );

  @override
  Widget build(BuildContext context) => UserActionView(
    userId: userId,
    // A typed route in this section's own stack: no path to resolve against
    // the whole router, and the step is replaced so Back never lands on it.
    onOpened: (caseId) => unawaited(
      context.router.replace(
        AdminCaseRoute(caseId: caseId, applyAction: true),
      ),
    ),
  );
}
