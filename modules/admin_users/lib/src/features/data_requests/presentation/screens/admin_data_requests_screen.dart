import 'package:admin_users/src/common/presentation/blocs/user_list_bloc.dart';
import 'package:admin_users/src/features/data_requests/presentation/blocs/data_requests_bloc.dart';
import 'package:admin_users/src/features/data_requests/presentation/widgets/data_requests_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The data-subject requests of a user (BRQ-13 S3 step 3, A12), at
/// `/home/users/profile/:userId/data-requests`; the profile opens it when
/// it was opened with the data-subject-request reason.
@RoutePage()
class AdminDataRequestsScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const AdminDataRequestsScreen({
    @PathParam('userId') required this.userId,
    super.key,
  });

  final String userId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        sl<DataRequestsBloc>()..add(UserListStartedEvent(scope: userId)),
    child: this,
  );

  @override
  Widget build(BuildContext context) =>
      DataRequestsView(userId: userId, onBack: () => context.router.maybePop());
}
