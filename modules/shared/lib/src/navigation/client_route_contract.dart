import 'package:equatable/equatable.dart';

/// A typed request to open a screen another client module owns.
///
/// A module never imports another feature module's routes: it asks for a
/// contract with `context.openClientRoute(contract)`, and the client app
/// registers what each contract opens (`ClientRouteRegistry`).
abstract class ClientRouteContract extends Equatable {
  const ClientRouteContract();

  @override
  List<Object?> get props => const [];
}

/// What a guest asked for on a registration wall or the ⊕ action.
enum SignInMode {
  /// «Зарегистрироваться».
  register,

  /// «Уже есть аккаунт? Войти» and ⊕.
  signIn,
}

/// Opens the sign-in flow over the current screen (BRQ-01 R18, S11,
/// AC22). Closing the flow returns to the screen it was opened from.
///
/// Both modes open the same flow until the phone sign-in and registration
/// screens (Stories 101.2, 101.3) split them.
class SignInRouteContract extends ClientRouteContract {
  const SignInRouteContract({this.mode = SignInMode.signIn});

  final SignInMode mode;

  @override
  List<Object?> get props => [mode];
}

/// The tabs of the client main navigation, in their order (BRQ-01 R18:
/// Feed · My events · ⊕ · Notifications · Profile; ⊕ is an action, not a
/// tab).
enum ClientMainTab { feed, myEvents, notifications, profile }
