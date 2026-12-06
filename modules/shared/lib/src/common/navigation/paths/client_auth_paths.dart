import 'package:shared/src/common/navigation/paths/client_path_builder.dart';

/// Pages of the auth flows that other modules and the app open (BRQ-01).
abstract final class ClientAuthPaths {
  /// A root path: the phone verification, pushed over the whole app (Story
  /// 101.4). It pops with `true` once the phone is verified.
  static const String phoneVerification = '/verify-phone';

  /// A root path: the risk acknowledgment (Story 104.1). It pops with `true`
  /// once accepted.
  static const String riskAcknowledgment = '/risk-acknowledgment/:kind';

  /// Gate paths: the app router turns them into the sign-in, registration and
  /// deletion states of the root stack and blocks the navigation itself.
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String deletionNotice = '/deletion-notice';

  /// [mode] is the `name` of `SignInMode`.
  static String signInWith({String? mode}) =>
      buildClientPath(signIn, query: {'mode': mode});

  static String riskAcknowledgmentFor(String kind) =>
      buildClientPath(riskAcknowledgment, params: {'kind': kind});

  /// [dueOn] is an ISO 8601 date.
  static String deletionNoticeDue({String? dueOn}) =>
      buildClientPath(deletionNotice, query: {'dueOn': dueOn});
}
