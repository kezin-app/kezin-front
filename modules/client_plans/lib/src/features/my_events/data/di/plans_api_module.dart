import 'package:client_plans/src/common/plans/data/api/kezin_plans_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated plans client on the API client that sends the bearer token:
/// every operation belongs to a signed-in user.
@module
abstract class PlansApiModule {
  @lazySingleton
  KezinPlansApi plansApi(@Named('protectedApiClient') ApiClient apiClient) =>
      apiClient.createGeneratedClient(KezinPlansApi.new);
}
