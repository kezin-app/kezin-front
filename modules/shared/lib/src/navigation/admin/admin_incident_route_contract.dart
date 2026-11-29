import 'package:shared/src/navigation/admin/admin_route_contract.dart';

/// Opens one security incident (BRQ-13 A14). The owning module registers
/// the screen when the incidents section is built; until it does, the staff
/// alerts show an incident alert without a link.
final class AdminIncidentRouteContract extends AdminRouteContract {
  const AdminIncidentRouteContract({required this.incidentId});

  final String incidentId;

  @override
  List<Object?> get props => [incidentId];
}
