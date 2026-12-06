import 'package:shared/src/features/admin/presentation/navigation/admin_route_contract.dart';

/// Opens one security incident (BRQ-13 A14). The owning module registers
/// the screen (under the compliance section); a role that cannot open it gets
/// the staff alert without a link.
final class AdminIncidentRouteContract extends AdminRouteContract {
  const AdminIncidentRouteContract({required this.incidentId});

  final String incidentId;

  @override
  List<Object?> get props => [incidentId];
}
