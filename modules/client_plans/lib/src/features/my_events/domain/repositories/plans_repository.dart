import 'package:client_plans/src/features/my_events/domain/entities/plan_item.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The plans module (`plans_list_my_events`) as the client uses it.
abstract interface class PlansRepository {
  /// One section of My events, sorted by start time by the server; the
  /// last successful list of the section is remembered for the session.
  FutureEither<List<PlanItem>> listMyEvents(PlanSection section);

  /// The last successful list of [section] in this session, or null.
  Either<Failure, List<PlanItem>?> cached(PlanSection section);
}
