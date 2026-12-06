import 'package:shared/src/features/admin/presentation/navigation/admin_route_contract.dart';

/// Opens the list of age reviews: retries to register with another date of
/// birth that a moderator decides (BRQ-13 A7; BRQ-01 A14, AC10).
final class AdminAgeReviewsRouteContract extends AdminRouteContract {
  const AdminAgeReviewsRouteContract();

  @override
  List<Object?> get props => const [];
}
