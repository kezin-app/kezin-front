import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:shared/shared.dart';

/// What each cross-module route contract opens in the client app (BRQ-01
/// R18, AC22).
///
/// Both sign-in modes open the phone sign-in over the shell; it also
/// replaces the registration when its token expired (Story 101.3, D6).
/// The registration replaces the sign-in flow for an identity without an
/// account (BRQ-01 S5).
ClientRouteRegistry buildClientRouteRegistry(
  SignInRequest signInRequest,
  RegistrationRequest registrationRequest,
) => ClientRouteRegistry()
  ..register<SignInRouteContract>((_) {
    signInRequest.request();
    registrationRequest.clear();
  })
  ..register<RegistrationRouteContract>((_) {
    registrationRequest.request();
    signInRequest.clear();
  });
