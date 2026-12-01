import 'package:admin_users/src/features/user_search/presentation/blocs/user_search/user_search_bloc.dart';
import 'package:admin_users/src/features/user_search/presentation/blocs/users_section_access/users_section_access_bloc.dart';
import 'package:admin_users/src/features/user_search/presentation/widgets/user_search_view.dart';
import 'package:admin_users/src/features/user_search/presentation/widgets/users_section_links.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The users list with its search (BRQ-13 S3 step 1), the `users` section
/// of the shell.
@RoutePage()
class AdminUserSearchScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const AdminUserSearchScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            sl<UserSearchBloc>()..add(const UserSearchStartedEvent()),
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
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      UsersSectionLinks(),
      Expanded(child: UserSearchView()),
    ],
  );
}
