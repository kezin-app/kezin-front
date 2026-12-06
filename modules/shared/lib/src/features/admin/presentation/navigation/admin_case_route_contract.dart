import 'package:shared/src/features/admin/presentation/navigation/admin_route_contract.dart';

/// Opens one case of the moderation queue (BRQ-13 S1 step 3). The owning
/// module (`admin_moderation`) registers the screen; until it does, the
/// queue shows no link to a case.
final class AdminCaseRouteContract extends AdminRouteContract {
  const AdminCaseRouteContract({required this.caseId});

  final String caseId;

  @override
  List<Object?> get props => [caseId];
}
