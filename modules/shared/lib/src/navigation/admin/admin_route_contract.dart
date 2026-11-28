import 'package:equatable/equatable.dart';

/// A typed request to open a screen another admin module owns (ADMIN-
/// MODULES.md §4).
///
/// A module never imports another admin module's routes: it asks the
/// `AdminRouteRegistry` to open a contract, and `apps/admin_app` registers
/// what each contract opens. A contract without a registered opener hides
/// its link (`AdminRouteRegistry.canOpen`).
abstract class AdminRouteContract extends Equatable {
  const AdminRouteContract();

  @override
  List<Object?> get props => const [];
}
