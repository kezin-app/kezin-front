import 'package:admin_users/src/common/presentation/blocs/user_list_bloc.dart';
import 'package:admin_users/src/common/presentation/blocs/users_section_access/users_section_access_bloc.dart';
import 'package:admin_users/src/features/account_deletions/presentation/blocs/account_deletions_bloc.dart';
import 'package:admin_users/src/features/account_deletions/presentation/widgets/account_deletions_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The deletion monitor (BRQ-13 R8, A11), at `/home/users/deletions`.
@RoutePage()
class AdminAccountDeletionsScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const AdminAccountDeletionsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            sl<AccountDeletionsBloc>()..add(const UserListStartedEvent()),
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
  Widget build(BuildContext context) => const AccountDeletionsView();
}
