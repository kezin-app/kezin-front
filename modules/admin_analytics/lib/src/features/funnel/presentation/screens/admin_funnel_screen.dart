import 'package:admin_analytics/src/common/presentation/blocs/categories/analytics_categories_bloc.dart';
import 'package:admin_analytics/src/features/funnel/presentation/blocs/counters/counters_bloc.dart';
import 'package:admin_analytics/src/features/funnel/presentation/blocs/funnel/funnel_bloc.dart';
import 'package:admin_analytics/src/features/funnel/presentation/widgets/funnel_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The funnel and the daily counters (BRQ-14 S4), at `/home/metrics/funnel`.
@RoutePage()
class AdminFunnelScreen extends StatelessWidget implements AutoRouteWrapper {
  const AdminFunnelScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) => sl<FunnelBloc>()..add(const FunnelStartedEvent()),
      ),
      BlocProvider(
        create: (context) =>
            sl<CountersBloc>()..add(const CountersStartedEvent()),
      ),
      BlocProvider(
        create: (context) =>
            sl<AnalyticsCategoriesBloc>()
              ..add(const AnalyticsCategoriesStartedEvent()),
      ),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => const FunnelView();
}
