import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/presentation/navigation/account_deletion_request.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:shared/shared.dart';

/// The one place that decides what a path does for a guest and for the
/// states that are not routes (BRQ-01 R18, S11, AC20, AC22).
///
/// - The sign-in, sign-up and deletion-notice gate paths flip the matching
///   request of the root stack and block the navigation itself.
/// - A guest who opens a profile or a request meets the registration wall; a
///   signed-in user drops that wall first, so Back leaves the page for the
///   screen the guest came from.
/// - A guest who reports meets the complaint channel.
/// - A guest who opens the chat or the event form is signed in first, with a
///   pending action that resumes after sign-in.
/// - A guest who blocks someone is signed in first; the in-app scanner needs
///   a signed-in user.
/// - The phone verification (`ClientAuthPaths.phoneVerification`) opens only
///   for a signed-in user whose phone is not verified yet (BRQ-01 R6, A12): a
///   guest and a verified user are refused.
class ClientAppRouteGuard extends AutoRouteGuard {
  ClientAppRouteGuard({
    required this.isSignedIn,
    required this.isPhoneVerified,
    required this.signInRequest,
    required this.registrationRequest,
    required this.accountDeletionRequest,
    required this.pendingWriter,
    required this.profileWallName,
    required this.requestWallName,
  });

  final bool Function() isSignedIn;

  /// Whether the signed-in user's phone is verified (false for a guest).
  final bool Function() isPhoneVerified;
  final SignInRequest signInRequest;
  final RegistrationRequest registrationRequest;
  final AccountDeletionRequest accountDeletionRequest;
  final PendingIntentWriter pendingWriter;

  /// Route names of the registration walls (`ProfileWallRoute.name`,
  /// `RequestWallRoute.name`).
  final String profileWallName;
  final String requestWallName;

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final route = resolver.route;
    final query = route.queryParams;
    final params = route.params;
    switch (route.path) {
      case ClientAuthPaths.signIn:
        resolver.next(false);
        registrationRequest.clear();
        signInRequest.request();
      case ClientAuthPaths.signUp:
        resolver.next(false);
        registrationRequest.request();
        signInRequest.clear();
      case ClientAuthPaths.deletionNotice:
        resolver.next(false);
        signInRequest.clear();
        registrationRequest.clear();
        accountDeletionRequest.request(
          dueOn: DateTime.tryParse(query.optString('dueOn') ?? ''),
        );
      case ClientProfilePaths.publicProfile:
        if (isSignedIn()) {
          router.removeWhere((r) => r.name == profileWallName);
          resolver.next();
          return;
        }
        resolver.next(false);
        unawaited(
          router.pushPath(
            ClientAppPaths.profileWallOf(params.getString('userId')),
          ),
        );
      case ClientProfilePaths.requestDetail:
        if (isSignedIn()) {
          router.removeWhere((r) => r.name == requestWallName);
          resolver.next();
          return;
        }
        resolver.next(false);
        unawaited(
          router.pushPath(
            ClientAppPaths.requestWallOf(params.getString('requestId')),
          ),
        );
      case ClientSafetyPaths.reportForm:
        if (isSignedIn()) {
          resolver.next();
          return;
        }
        resolver.next(false);
        unawaited(
          router.pushPath(
            ClientSafetyPaths.guestComplaintOf(
              kind: query.optString('kind') ?? ReportTargetKind.platform.name,
              targetId: query.optString('targetId'),
              subject: query.optString('subject'),
              authorId: query.optString('authorId'),
              authorName: query.optString('authorName'),
            ),
          ),
        );
      case ClientChatsPaths.chat:
        if (isSignedIn()) {
          resolver.next();
          return;
        }
        resolver.next(false);
        unawaited(
          _signIn(
            PendingAction(
              type: PendingAction.openChatType,
              eventId: params.getString('eventId'),
            ),
          ),
        );
      case ClientEventsPaths.eventEditor:
        if (isSignedIn()) {
          resolver.next();
          return;
        }
        resolver.next(false);
        unawaited(
          _signIn(const PendingAction(type: PendingAction.createEventType)),
        );
      case ClientSafetyPaths.block:
        if (isSignedIn()) {
          resolver.next();
          return;
        }
        resolver.next(false);
        unawaited(_signIn());
      case ClientAttendancePaths.scanner:
        resolver.next(isSignedIn());
      case ClientAuthPaths.phoneVerification:
        resolver.next(isSignedIn() && !isPhoneVerified());
      default:
        resolver.next();
    }
  }

  Future<void> _signIn([PendingIntent? intent]) async {
    if (intent != null) await pendingWriter.write(intent);
    registrationRequest.clear();
    signInRequest.request();
  }
}
