import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:shared/shared.dart';

/// What each cross-module route contract opens in the client app (BRQ-01
/// R18, AC22).
///
/// Both sign-in modes open the phone sign-in over the shell until Story
/// 101.3 splits sign-in and registration. The registration entry replaces
/// the sign-in flow; until 101.3 it is a placeholder (Story 101.2, D5).
ClientRouteRegistry buildClientRouteRegistry(
  SignInRequest signInRequest,
  RegistrationRequest registrationRequest,
) => ClientRouteRegistry()
  ..register<SignInRouteContract>((_) => signInRequest.request())
  ..register<RegistrationRouteContract>((_) {
    registrationRequest.request();
    signInRequest.clear();
  });
