import 'package:client_plans/src/common/plans/data/api/kezin_plans_api.dart';
import 'package:injectable/injectable.dart';

/// The `plans_*` operations of the generated `/v1` client.
abstract interface class PlansRemoteDataSource {
  Future<PlanItemPageResponse> listMyEvents(String section);
}

@Singleton(as: PlansRemoteDataSource)
class PlansRemoteDataSourceImpl implements PlansRemoteDataSource {
  PlansRemoteDataSourceImpl(this._api);

  final KezinPlansApi _api;

  @override
  Future<PlanItemPageResponse> listMyEvents(String section) =>
      _api.plans.plansListMyEvents(section: PlanSection(section), limit: 100);
}
