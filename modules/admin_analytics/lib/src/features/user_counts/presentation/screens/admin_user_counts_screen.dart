import 'package:admin_analytics/src/features/user_counts/presentation/blocs/daily_counts/kz_daily_counts_bloc.dart';
import 'package:admin_analytics/src/features/user_counts/presentation/blocs/summary/kz_user_count_summary_bloc.dart';
import 'package:admin_analytics/src/features/user_counts/presentation/blocs/user_counts_export/kz_user_counts_export_bloc.dart';
import 'package:admin_analytics/src/features/user_counts/presentation/widgets/user_counts_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The users from Kazakhstan (BRQ-13 S4), at `/home/metrics/users`.
@RoutePage()
class AdminUserCountsScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const AdminUserCountsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            sl<KzUserCountSummaryBloc>()
              ..add(const KzUserCountSummaryStartedEvent()),
      ),
      BlocProvider(
        create: (context) =>
            sl<KzDailyCountsBloc>()..add(const KzDailyCountsStartedEvent()),
      ),
      BlocProvider(create: (context) => sl<KzUserCountsExportBloc>()),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => const UserCountsView();
}
