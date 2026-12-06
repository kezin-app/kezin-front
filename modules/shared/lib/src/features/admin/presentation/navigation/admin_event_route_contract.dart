import 'package:shared/src/features/admin/presentation/navigation/admin_route_contract.dart';

/// Opens the staff view of one event card (BRQ-13 S4). [caseId] is set
/// when it is opened from a case. The owning module (`admin_events`)
/// registers the screen, and until it does the case view shows no link.
final class AdminEventRouteContract extends AdminRouteContract {
  const AdminEventRouteContract({required this.eventId, this.caseId});

  final String eventId;

  /// The case the event is opened from.
  final String? caseId;

  @override
  List<Object?> get props => [eventId, caseId];
}
