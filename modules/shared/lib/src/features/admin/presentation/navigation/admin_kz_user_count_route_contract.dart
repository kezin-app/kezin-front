import 'package:shared/src/features/admin/presentation/navigation/admin_route_contract.dart';

/// Opens the counter of users from Kazakhstan (BRQ-13 A13). The owning
/// module registers the screen when the metrics section is built; until it
/// does, the user-count alert is shown without a link.
final class AdminKzUserCountRouteContract extends AdminRouteContract {
  const AdminKzUserCountRouteContract();

  @override
  List<Object?> get props => const [];
}
