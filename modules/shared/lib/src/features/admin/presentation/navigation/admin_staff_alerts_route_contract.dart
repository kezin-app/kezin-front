import 'package:shared/src/features/admin/presentation/navigation/admin_route_contract.dart';

/// Opens the staff alerts: deadline alerts at 80 %, the emergency admin
/// notice, the user-count early warning and incident countdowns (BRQ-13 A2,
/// A13, A14, A17). The owning module (`admin_moderation`) registers the
/// screen; until it does, no link to it is shown.
final class AdminStaffAlertsRouteContract extends AdminRouteContract {
  const AdminStaffAlertsRouteContract();

  @override
  List<Object?> get props => const [];
}
