import 'package:admin_analytics/src/common/presentation/blocs/categories/analytics_categories_bloc.dart';
import 'package:admin_analytics/src/features/metrics/presentation/blocs/metrics/metrics_bloc.dart';
import 'package:admin_analytics/src/features/metrics/presentation/blocs/metrics_export/metrics_export_bloc.dart';
import 'package:admin_analytics/src/features/metrics/presentation/widgets/metrics_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The metrics (BRQ-13 S8), at `/home/metrics`: Weekly Attended
/// Participations, and the Attendance Rate and Fill Rate of each event.
@RoutePage()
class AdminMetricsScreen extends StatelessWidget implements AutoRouteWrapper {
  const AdminMetricsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            sl<MetricsBloc>()..add(const MetricsStartedEvent()),
      ),
      BlocProvider(create: (context) => sl<MetricsExportBloc>()),
      BlocProvider(
        create: (context) =>
            sl<AnalyticsCategoriesBloc>()
              ..add(const AnalyticsCategoriesStartedEvent()),
      ),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => const MetricsView();
}
