import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:shared/shared.dart';

/// What each cross-module route contract opens in the client app (BRQ-01
/// R18, AC22).
///
/// Both sign-in modes open the current auth flow over the shell until
/// Stories 101.2 / 101.3 split sign-in and registration.
ClientRouteRegistry buildClientRouteRegistry(SignInRequest signInRequest) =>
    ClientRouteRegistry()
      ..register<SignInRouteContract>((_) => signInRequest.request());
