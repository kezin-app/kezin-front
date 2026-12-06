import 'package:shared/src/features/admin/presentation/navigation/admin_route_contract.dart';

/// Opens the stop-word list used to screen events before publication
/// (BRQ-04 S5, R11; BRQ-13 4.3). The owning module (`admin_moderation`)
/// registers the screen; until it does, no link to it is shown.
final class AdminStopWordsRouteContract extends AdminRouteContract {
  const AdminStopWordsRouteContract();

  @override
  List<Object?> get props => const [];
}
