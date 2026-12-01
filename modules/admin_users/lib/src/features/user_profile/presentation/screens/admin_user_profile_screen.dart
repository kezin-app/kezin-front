import 'package:admin_users/src/features/user_profile/presentation/blocs/user_profile/user_profile_bloc.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_profile_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The staff profile of one user (BRQ-13 S3 step 2, R7), at
/// `/home/users/profile/:userId`. [caseId] is set when it is opened from a
/// case (query `caseId`): the reason is then case review and nobody is
/// asked.
@RoutePage()
class AdminUserProfileScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const AdminUserProfileScreen({
    @PathParam('userId') required this.userId,
    @QueryParam('caseId') this.caseId,
    super.key,
  });

  final String userId;
  final String? caseId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        sl<UserProfileBloc>()
          ..add(UserProfileStartedEvent(userId: userId, caseId: caseId)),
    child: this,
  );

  @override
  Widget build(BuildContext context) =>
      UserProfileView(onBack: () => context.router.maybePop());
}
