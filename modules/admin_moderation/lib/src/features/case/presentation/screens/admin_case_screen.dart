import 'package:admin_moderation/src/features/case/presentation/blocs/case/case_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_action/case_action_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_age_check/case_age_check_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_assignment/case_assignment_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_reply/case_reply_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_triage/case_triage_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/reply_templates/reply_templates_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/widgets/case_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// One case of the moderation section (BRQ-13 S1 step 3), at
/// `/home/moderation/cases/:caseId`.
@RoutePage()
class AdminCaseScreen extends StatelessWidget implements AutoRouteWrapper {
  const AdminCaseScreen({
    @PathParam('caseId') required this.caseId,
    @QueryParam('applyAction') this.applyAction = false,
    super.key,
  });

  final String caseId;

  /// Open the action dialog once the case is loaded (the one-step action
  /// from a user's profile, BRQ-13 S3 step 2).
  final bool applyAction;

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) => sl<CaseBloc>()..add(CaseStartedEvent(caseId)),
      ),
      BlocProvider(create: (context) => sl<CaseAssignmentBloc>()),
      BlocProvider(create: (context) => sl<CaseTriageBloc>()),
      BlocProvider(create: (context) => sl<CaseActionBloc>()),
      BlocProvider(create: (context) => sl<CaseAgeCheckBloc>()),
      BlocProvider(create: (context) => sl<CaseReplyBloc>()),
      BlocProvider(create: (context) => sl<ReplyTemplatesBloc>()),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) =>
      CaseView(applyActionOnOpen: applyAction);
}
