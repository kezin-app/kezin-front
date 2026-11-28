import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/src/navigation/client_route_contract.dart';
import 'package:shared/src/navigation/pending_intent.dart';

/// Opens the screen behind a [ClientRouteContract] of type [T].
typedef ClientRouteOpener<T extends ClientRouteContract> = void Function(
  T contract,
);

/// Maps each [ClientRouteContract] type to what opens it.
///
/// The client app creates one registry, registers an opener per contract
/// and provides it with a `RepositoryProvider`; modules open screens of
/// other modules only through it (`context.openClientRoute`).
class ClientRouteRegistry {
  final Map<Type, void Function(ClientRouteContract contract)> _openers = {};

  /// Registers [opener] for the contracts of type [T]; a later
  /// registration of the same type replaces it.
  void register<T extends ClientRouteContract>(ClientRouteOpener<T> opener) {
    _openers[T] = (contract) => opener(contract as T);
  }

  /// Whether an opener is registered for the type of [contract].
  bool canOpen(ClientRouteContract contract) =>
      _openers.containsKey(contract.runtimeType);

  /// Opens [contract]; throws a [StateError] when its type has no opener.
  void open(ClientRouteContract contract) {
    final opener = _openers[contract.runtimeType];
    if (opener == null) {
      throw StateError(
        'No route is registered for ${contract.runtimeType}.',
      );
    }
    opener(contract);
  }
}

extension ClientRouteContextX on BuildContext {
  /// Opens [contract] through the [ClientRouteRegistry] provided above.
  void openClientRoute(ClientRouteContract contract) =>
      RepositoryProvider.of<ClientRouteRegistry>(this).open(contract);
}

extension SignInContextX on BuildContext {
  /// Opens sign-in and resumes [intent] afterwards: the app stores it
  /// (replacing an older one) before the flow opens (BRQ-01 R4, S2).
  void openSignInFor(
    PendingIntent intent, {
    SignInMode mode = SignInMode.signIn,
  }) => openClientRoute(SignInRouteContract(mode: mode, pending: intent));
}
