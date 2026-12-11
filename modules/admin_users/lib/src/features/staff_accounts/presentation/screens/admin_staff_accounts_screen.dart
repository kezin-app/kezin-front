import 'package:admin_users/src/common/presentation/blocs/user_list_bloc.dart';
import 'package:admin_users/src/common/presentation/blocs/users_section_access/users_section_access_bloc.dart';
import 'package:admin_users/src/features/staff_accounts/presentation/blocs/staff_accounts_bloc.dart';
import 'package:admin_users/src/features/staff_accounts/presentation/widgets/staff_accounts_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The staff accounts (BRQ-13 4.2, 4.3, R11), at `/home/users/staff`; super
/// admin only.
@RoutePage()
class AdminStaffAccountsScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const AdminStaffAccountsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            sl<StaffAccountsBloc>()..add(const UserListStartedEvent()),
      ),
      BlocProvider(
        create: (context) =>
            sl<UsersSectionAccessBloc>()
              ..add(const UsersSectionAccessStarted()),
      ),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => const StaffAccountsView();
}
