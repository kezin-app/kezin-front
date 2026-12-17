import 'package:client_plans/src/common/plans/data/api/plans_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated plans client on the API client that sends the bearer token:
/// every operation belongs to a signed-in user.
@module
abstract class PlansApiModule {
  @lazySingleton
  PlansApi plansApi(@Named('protectedApiClient') ApiClient apiClient) =>
      apiClient.createGeneratedClient(PlansApi.new);
}
