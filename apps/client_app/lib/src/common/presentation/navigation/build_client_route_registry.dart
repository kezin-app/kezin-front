import 'dart:async';

import 'package:client_app/src/common/presentation/navigation/account_deletion_request.dart';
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
///
/// A [RiskAcknowledgmentRouteContract] (BRQ-01 S6, Story 104.1) is pushed
/// over the whole app with [openRiskAcknowledgment]; the result (null when
/// closed) is reported to the contract, like the phone verification.
///
/// A sign-in refused for a pending deletion opens the deletion state over
/// the guest shell and closes the sign-in flow ([accountDeletionRequest],
/// Story 101.6, D4). The appeal is opened by [openAppeal], which Epic 111
/// replaces (D5). Without either argument its contract has no opener.
///
/// A [ProfileRouteContract] opens the public profile for a signed-in viewer
/// ([isSignedIn]) through [openPublicProfile], and the registration wall
/// through [openProfileWall] for a guest, who triggers no profile request
/// (BRQ-01 S11, A26, AC20; BRQ-02 A13, AC13; Story 102.2, D2). Without both
/// arguments its contract has no opener.
///
/// A [RequestRouteContract] opens the request through [openRequest] for a
/// signed-in user ([isSignedIn]) and the registration wall through
/// [openRequestWall] for a guest; a [MyRequestsRouteContract] opens the list
/// through [openMyRequests] (Story 102.10).
///
/// An [EventRouteContract] opens the event page through [openEvent], for
/// guests and users alike (Story 103.2, D5).
///
/// A [ChatRouteContract] opens the event chat through [openChat] for a
/// signed-in user ([isSignedIn]); a guest is sent to sign-in with the pending
/// action `open_chat` (BRQ-09 AC3; Story 109.1). Without both arguments its
/// contract has no opener.
///
/// A [CreateEventRouteContract] opens the event form through
/// [openCreateEvent] for a signed-in user ([isSignedIn]); a guest is sent
/// to sign-in with the pending action `create_event` (BRQ-01 A27, BRQ-04
/// A1; Story 105.1, D2). Without both arguments its contract has no opener.
///
/// An [InviteUsersRouteContract] opens "Invite" through [openInviteUsers]
/// (Story 106.4).
///
/// A [PrivateInviteRouteContract] opens the page of a private link through
/// [openPrivateInvite] (Story 106.3).
///
/// An [EventQrRouteContract] opens the Organizer's QR code through
/// [openEventQr] (Story 108.1); without it the contract has no opener.
///
/// An [EventScannerRouteContract] opens the in-app scanner through
/// [openEventScanner] (Story 108.2); without it the contract has no opener.
///
/// An [EventCheckOffRouteContract] opens «Кто был» through
/// [openEventCheckOff] (Story 108.4), and so does the check-off reminder's
/// [AttendanceCheckOffRouteContract]; without it the contract has no opener,
/// and the Organizer's button stays hidden.
///
/// A [PrivateLinkRouteContract] opens the private link screen through
/// [openPrivateLink] for a signed-in user (Story 106.1).
///
/// A [DuplicateEventRouteContract] opens the creation form with a copy of
/// an own event through [openDuplicateEvent] (Story 105.7).
///
/// A [DataExportRouteContract] opens "Download my data" through
/// [openDataExport] (Story 102.8).
///
/// A [DeleteAccountRouteContract] opens the deletion flow through
/// [openAccountDeletion] (Story 102.7); without it the contract has no
/// opener.
///
/// A [ReportRouteContract] opens the report form through [openReport] for a
/// signed-in user ([isSignedIn]) and the complaint channel through
/// [openGuestComplaint] for a guest (BRQ-11 S1, A1; Stories 111.1, 111.2).
/// Without the three its contract has no opener.
///
/// A [SignInRouteContract] with a pending intent stores it through
/// [savePendingIntent] before the flow opens, whether or not the save
/// succeeds; a save that takes longer than [saveTimeout] does not hold the
/// flow back, and taps while it runs are ignored (Story 101.7, D3).
ClientRouteRegistry buildClientRouteRegistry(
  SignInRequest signInRequest,
  RegistrationRequest registrationRequest, {
  required Future<bool?> Function() openPhoneVerification,
  Future<bool?> Function(AcknowledgmentKind kind)? openRiskAcknowledgment,
  AccountDeletionRequest? accountDeletionRequest,
  void Function(AppealRouteContract contract)? openAppeal,
  void Function(String caseId)? openReportCase,
  void Function(String decisionId)? openModerationDecision,
  void Function(String decisionId)? openAutomatedDecision,
  void Function(BlockRouteContract contract)? openBlock,
  void Function()? openBlockedUsers,
  bool Function()? isSignedIn,
  void Function(String userId)? openPublicProfile,
  void Function(String userId)? openProfileWall,
  void Function(DeleteAccountRouteContract contract)? openAccountDeletion,
  void Function(DataExportRouteContract contract)? openDataExport,
  void Function(String requestId)? openRequest,
  void Function(String requestId)? openRequestWall,
  void Function(MyRequestsRouteContract contract)? openMyRequests,
  void Function(String eventId)? openEvent,
  void Function(String eventId)? openChat,
  void Function(CreateEventRouteContract contract)? openCreateEvent,
  void Function(DuplicateEventRouteContract contract)? openDuplicateEvent,
  void Function(ReportRouteContract contract)? openReport,
  void Function(ReportRouteContract contract)? openGuestComplaint,
  void Function(String eventId)? openEventQr,
  void Function(String eventId)? openEventScanner,
  void Function(String eventId)? openEventCheckOff,
  void Function(String eventId)? openPrivateLink,
  void Function(String token)? openPrivateInvite,
  void Function(String eventId)? openInviteUsers,
  Future<void> Function(PendingIntent intent)? savePendingIntent,
  void Function(Object error, StackTrace stackTrace)? onSaveError,
  Duration saveTimeout = const Duration(seconds: 2),
}) {
  var saving = false;
  final registry = ClientRouteRegistry()
    ..register<SignInRouteContract>((contract) {
      registrationRequest.clear();
      final pending = contract.pending;
      if (pending == null || savePendingIntent == null) {
        signInRequest.request();
        return;
      }
      // A second tap while the save runs changes nothing.
      if (saving) return;
      saving = true;
      // The intent is kept until a later sign-in or 24 h, also when the
      // guest abandons this sign-in (BRQ-01 A5): it is resumed by whichever
      // sign-in comes next.
      Future<void> saved;
      try {
        saved = savePendingIntent(pending);
      } on Object catch (error, stackTrace) {
        onSaveError?.call(error, stackTrace);
        saved = Future<void>.value();
      }
      unawaited(
        saved
            .timeout(saveTimeout)
            .onError<Object>((error, stackTrace) {
              onSaveError?.call(error, stackTrace);
            })
            .whenComplete(() {
              saving = false;
              signInRequest.request();
            }),
      );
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
  if (openRiskAcknowledgment != null) {
    registry.register<RiskAcknowledgmentRouteContract>((contract) {
      final Future<bool?> opened;
      try {
        opened = openRiskAcknowledgment(contract.kind);
      } on Object {
        contract.onCompleted(false);
        return;
      }
      unawaited(
        opened.then(
          (accepted) => contract.onCompleted(accepted ?? false),
          onError: (Object _) => contract.onCompleted(false),
        ),
      );
    });
  }
  if (accountDeletionRequest != null) {
    registry.register<AccountDeletionRouteContract>((contract) {
      signInRequest.clear();
      registrationRequest.clear();
      accountDeletionRequest.request(dueOn: contract.dueOn);
    });
  }
  if (openAppeal != null) {
    registry.register<AppealRouteContract>(openAppeal);
  }
  if (openReportCase != null) {
    registry.register<ReportCaseRouteContract>(
      (contract) => openReportCase(contract.caseId),
    );
  }
  if (openModerationDecision != null) {
    registry.register<ModerationDecisionRouteContract>(
      (contract) => openModerationDecision(contract.decisionId),
    );
  }
  if (openAutomatedDecision != null) {
    registry.register<AutomatedDecisionRouteContract>(
      (contract) => openAutomatedDecision(contract.decisionId),
    );
  }
  if (isSignedIn != null && openBlock != null) {
    registry.register<BlockRouteContract>((contract) {
      if (isSignedIn()) {
        openBlock(contract);
      } else {
        registry.open(const SignInRouteContract());
      }
    });
  }
  if (openBlockedUsers != null) {
    registry.register<BlockedUsersRouteContract>((_) => openBlockedUsers());
  }
  if (openMyRequests != null) {
    registry.register<MyRequestsRouteContract>(openMyRequests);
  }
  if (isSignedIn != null && openRequest != null && openRequestWall != null) {
    registry.register<RequestRouteContract>((contract) {
      if (isSignedIn()) {
        openRequest(contract.requestId);
      } else {
        openRequestWall(contract.requestId);
      }
    });
  }
  if (openEvent != null) {
    registry
      ..register<EventRouteContract>((contract) => openEvent(contract.eventId))
      // "Who was there" has its own screen with the attendance story; until
      // it registers its opener the event page opens instead (Story 110.1,
      // D3).
      ..register<AttendanceCheckOffRouteContract>(
        (contract) => openEvent(contract.eventId),
      );
  }
  if (isSignedIn != null && openChat != null) {
    registry.register<ChatRouteContract>((contract) {
      if (isSignedIn()) {
        openChat(contract.eventId);
      } else {
        registry.open(
          SignInRouteContract(
            pending: PendingAction(
              type: PendingAction.openChatType,
              eventId: contract.eventId,
            ),
          ),
        );
      }
    });
  }
  if (isSignedIn != null && openCreateEvent != null) {
    registry.register<CreateEventRouteContract>((contract) {
      if (isSignedIn()) {
        openCreateEvent(contract);
      } else {
        registry.open(
          const SignInRouteContract(
            pending: PendingAction(type: PendingAction.createEventType),
          ),
        );
      }
    });
  }
  if (openInviteUsers != null) {
    registry.register<InviteUsersRouteContract>(
      (contract) => openInviteUsers(contract.eventId),
    );
  }
  if (openPrivateInvite != null) {
    registry.register<PrivateInviteRouteContract>(
      (contract) => openPrivateInvite(contract.token),
    );
  }
  if (isSignedIn != null && openReport != null && openGuestComplaint != null) {
    registry.register<ReportRouteContract>((contract) {
      if (isSignedIn()) {
        openReport(contract);
      } else {
        openGuestComplaint(contract);
      }
    });
  }
  if (openEventQr != null) {
    registry.register<EventQrRouteContract>(
      (contract) => openEventQr(contract.eventId),
    );
  }
  if (openEventScanner != null) {
    registry.register<EventScannerRouteContract>(
      (contract) => openEventScanner(contract.eventId),
    );
  }
  if (openEventCheckOff != null) {
    registry
      ..register<EventCheckOffRouteContract>(
        (contract) => openEventCheckOff(contract.eventId),
      )
      // Replaces the event page fallback of the check-off reminder.
      ..register<AttendanceCheckOffRouteContract>(
        (contract) => openEventCheckOff(contract.eventId),
      );
  }
  if (openPrivateLink != null) {
    registry.register<PrivateLinkRouteContract>(
      (contract) => openPrivateLink(contract.eventId),
    );
  }
  if (openDuplicateEvent != null) {
    registry.register<DuplicateEventRouteContract>(openDuplicateEvent);
  }
  if (openDataExport != null) {
    registry.register<DataExportRouteContract>(openDataExport);
  }
  if (openAccountDeletion != null) {
    registry.register<DeleteAccountRouteContract>(openAccountDeletion);
  }
  if (isSignedIn != null &&
      openPublicProfile != null &&
      openProfileWall != null) {
    registry.register<ProfileRouteContract>((contract) {
      if (isSignedIn()) {
        openPublicProfile(contract.userId);
      } else {
        openProfileWall(contract.userId);
      }
    });
  }
  return registry;
}
