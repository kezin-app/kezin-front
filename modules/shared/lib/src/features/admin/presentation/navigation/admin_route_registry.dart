import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/src/features/admin/presentation/navigation/admin_route_contract.dart';

/// Opens the screen behind an [AdminRouteContract] of type [T].
typedef AdminRouteOpener<T extends AdminRouteContract> = void Function(
  T contract,
);

/// Maps each [AdminRouteContract] type to what opens it.
///
/// `apps/admin_app` creates one registry, the owning module registers an
/// opener per contract, and the app provides it with a
/// `RepositoryProvider`; modules open screens of other modules only through
/// it (`context.openAdminRoute`) and show a link only while
/// `context.canOpenAdminRoute` is true.
class AdminRouteRegistry {
  final Map<Type, void Function(AdminRouteContract contract)> _openers = {};

  /// Registers [opener] for the contracts of type [T]; a later
  /// registration of the same type replaces it.
  void register<T extends AdminRouteContract>(AdminRouteOpener<T> opener) {
    _openers[T] = (contract) => opener(contract as T);
  }

  /// Whether an opener is registered for the type of [contract].
  bool canOpen(AdminRouteContract contract) =>
      _openers.containsKey(contract.runtimeType);

  /// Opens [contract]; throws a [StateError] when its type has no opener.
  void open(AdminRouteContract contract) {
    final opener = _openers[contract.runtimeType];
    if (opener == null) {
      throw StateError('No admin route is registered for $contract');
    }
    opener(contract);
  }
}

extension AdminRouteContextX on BuildContext {
  /// Whether the [AdminRouteRegistry] provided above can open [contract].
  bool canOpenAdminRoute(AdminRouteContract contract) =>
      RepositoryProvider.of<AdminRouteRegistry>(this).canOpen(contract);

  /// Opens [contract] through the [AdminRouteRegistry] provided above.
  void openAdminRoute(AdminRouteContract contract) =>
      RepositoryProvider.of<AdminRouteRegistry>(this).open(contract);
}
