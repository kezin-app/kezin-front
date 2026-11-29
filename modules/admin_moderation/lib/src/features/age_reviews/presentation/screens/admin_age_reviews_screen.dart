import 'package:admin_moderation/src/features/age_reviews/presentation/blocs/age_review_decision/age_review_decision_bloc.dart';
import 'package:admin_moderation/src/features/age_reviews/presentation/blocs/age_reviews/age_reviews_bloc.dart';
import 'package:admin_moderation/src/features/age_reviews/presentation/widgets/age_reviews_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The age reviews (BRQ-01 A14, AC10; BRQ-13 A7), at
/// `/home/moderation/age-reviews`: re-registration attempts with another date
/// of birth that a moderator decides.
@RoutePage()
class AdminAgeReviewsScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const AdminAgeReviewsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            sl<AgeReviewsBloc>()..add(const AgeReviewsStartedEvent()),
      ),
      BlocProvider(create: (context) => sl<AgeReviewDecisionBloc>()),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => const AgeReviewsView();
}
