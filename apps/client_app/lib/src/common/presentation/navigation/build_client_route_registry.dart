import 'dart:async';

import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:shared/shared.dart';

/// What each cross-module route contract opens in the client app (BRQ-01
/// R18, AC22).
///
/// Both sign-in modes open the phone sign-in over the shell; it also
/// replaces the registration when its token expired (Story 101.3, D6).
/// The registration replaces the sign-in flow for an identity without an
/// account (BRQ-01 S5). The phone verification (BRQ-01 R6, Story 101.4
/// D5) is pushed over the whole app with [openPhoneVerification], whose
/// result (null when closed) is reported to the contract.
ClientRouteRegistry buildClientRouteRegistry(
  SignInRequest signInRequest,
  RegistrationRequest registrationRequest, {
  required Future<bool?> Function() openPhoneVerification,
}) {
  final registry = ClientRouteRegistry()
    ..register<SignInRouteContract>((_) {
      signInRequest.request();
      registrationRequest.clear();
    })
    ..register<RegistrationRouteContract>((_) {
      registrationRequest.request();
      signInRequest.clear();
    })
    ..register<PhoneVerificationRouteContract>((contract) {
      // A synchronous throw of the opener also completes with false.
      final Future<bool?> opened;
      try {
        opened = openPhoneVerification();
      } on Object {
        contract.onCompleted(false);
        return;
      }
      unawaited(
        opened.then(
          (verified) => contract.onCompleted(verified ?? false),
          onError: (Object _) => contract.onCompleted(false),
        ),
      );
    });
  return registry;
}
