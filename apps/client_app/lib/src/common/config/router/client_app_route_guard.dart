import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/common/presentation/navigation/account_deletion_request.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:client_auth/client_auth.dart'
    show AuthWrapperRoute, RegistrationRoute;
import 'package:client_events/client_events.dart';
import 'package:client_feed/client_feed.dart';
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
/// - Any other path is closed to a guest: it never builds its screen and
///   sends no request. The guest meets the sign-in flow instead, with the
///   Profile tab as the pending destination for the account pages (BRQ-01 R1,
///   S2, S11). Only the paths in [_guestPaths] stay open: the event page, the
///   private invitation, the complaint channel, the onboarding and the walls.
/// - The sign-in flow and the registration above a page pushed over the root
///   (`AuthFlowPresenter`) open only while the presenter has them requested; a
///   link to them opens nothing.
/// - A suspended, banned, deletion-pending or deleted account has the
///   full-screen state instead of the app (BRQ-01 A19): every path is
///   refused, except the appeal chain of a suspended or banned account
///   (`x-allow-restricted-session`).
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
    this.accountStatus,
  });

  /// The account status of the signed-in user; null for a guest or while
  /// unknown (treated as active).
  final UserStatus? Function()? accountStatus;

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
    if (_stateReplacesApp(route)) {
      resolver.next(false);
      return;
    }
    // The flows presented above a page pushed over the root open only for
    // the presenter, while the matching request stands.
    if (route.name == AuthWrapperRoute.name) {
      resolver.next(signInRequest.presentedAbove.value);
      return;
    }
    if (route.name == RegistrationRoute.name) {
      resolver.next(registrationRequest.presentedAbove.value);
      return;
    }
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
      case ClientAppPaths.profileWall || ClientAppPaths.requestWall:
        // The walls are for a guest; a signed-in user never sees one.
        resolver.next(!isSignedIn());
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
        if (isSignedIn() || _guestMayOpen(route)) {
          resolver.next();
          return;
        }
        resolver.next(false);
        unawaited(_guestWall(route));
    }
  }

  /// What a guest may open without signing in (BRQ-01 R1): the event page, a
  /// private invitation (restricted view, BRQ-07), the guest complaint
  /// channel, the onboarding and the walls (handled in [onNavigation]).
  static final Set<String> _guestPaths = {
    ClientEventsPaths.eventPage,
    ClientEventsPaths.privateInvite,
    ClientSafetyPaths.guestComplaint,
  };

  /// The account pages a guest reaches by a link: after sign-in the user
  /// lands on the Profile tab, where they open from.
  static final Set<String> _accountPaths = {
    ClientProfilePaths.myRequests,
    ClientProfilePaths.dataExport,
    ClientProfilePaths.deleteAccount,
    ClientSafetyPaths.blockedUsers,
    ClientNotificationsPaths.settings,
  };

  /// The steps of the event form that follow `ClientEventsPaths.eventEditor`.
  static const Set<String> _createEventSteps = {
    EventPlacePickerRoute.name,
    EventPlaceDetailRoute.name,
  };

  /// Decisions and appeals stay open for a suspended or banned account.
  static final Set<String> _restrictedAllowed = {
    ClientSafetyPaths.appeal,
    ClientSafetyPaths.decision,
    ClientSafetyPaths.automatedDecision,
    ClientSafetyPaths.reportCase,
  };

  /// A page opened over the whole app by its path. The steps inside a flow
  /// (`phone`, `code`, ...) have relative paths and are guarded by the flow
  /// that opens them; the root (`/`) holds the shell.
  static bool _isRootPage(RouteMatch<dynamic> route) =>
      route.path.startsWith('/') && route.path != '/';

  bool _guestMayOpen(RouteMatch<dynamic> route) =>
      !_isRootPage(route) ||
      _guestPaths.contains(route.path) ||
      route.name == OnboardingRoute.name;

  /// A signed-in account that is not active shows its full-screen state in
  /// place of the app (BRQ-01 A19).
  bool _stateReplacesApp(RouteMatch<dynamic> route) {
    if (!isSignedIn() || !_isRootPage(route)) return false;
    final status = accountStatus?.call() ?? UserStatus.active;
    return switch (status) {
      UserStatus.active => false,
      UserStatus.suspended || UserStatus.banned => !_restrictedAllowed.contains(
        route.path,
      ),
      UserStatus.deletionRequested || UserStatus.deleted => true,
    };
  }

  /// A guest opened a path that needs an account: the sign-in flow opens
  /// and the screen is never built. The gates of the sign-in itself (phone
  /// verification, risk acknowledgment) have no guest meaning and just
  /// refuse.
  Future<void> _guestWall(RouteMatch<dynamic> route) async {
    if (route.path == ClientAuthPaths.riskAcknowledgment) return;
    if (_accountPaths.contains(route.path)) {
      await _signIn(const PendingDestination.tab(ClientMainTab.profile));
    } else if (_createEventSteps.contains(route.name)) {
      await _signIn(const PendingAction(type: PendingAction.createEventType));
    } else {
      await _signIn();
    }
  }

  Future<void> _signIn([PendingIntent? intent]) async {
    if (intent != null) await pendingWriter.write(intent);
    registrationRequest.clear();
    signInRequest.request();
  }
}
