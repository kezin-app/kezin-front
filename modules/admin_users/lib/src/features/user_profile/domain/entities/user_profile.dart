import 'package:admin_users/src/common/domain/entities/admin_user_status.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_privacy_level.dart';
import 'package:equatable/equatable.dart';

enum UserSignInMethod { sms, apple, google }

/// Who set the Commercial badge: the user, or a moderator (a badge a
/// moderator set cannot be turned off by the user; BRQ-02 S7, A11).
enum UserCommercialSetBy { user, moderator }

/// The consents the profile shows (BRQ-13 S3 step 2): C1 (personal data),
/// C2 (location), C5 (marketing).
enum UserConsentType { c1, c2, c5 }

/// One legal document a consent was given to.
final class UserConsentDocument extends Equatable {
  const UserConsentDocument({
    required this.documentType,
    required this.version,
  });

  /// The server's document type, e.g. `personal_data_consent`.
  final String documentType;
  final String version;

  @override
  List<Object?> get props => [documentType, version];
}

/// A consent with the time it was recorded and the version of each
/// document (BRQ-13 S3 step 2).
final class UserConsent extends Equatable {
  const UserConsent({
    required this.type,
    required this.granted,
    required this.recordedAt,
    required this.documents,
  });

  final UserConsentType type;
  final bool granted;
  final DateTime recordedAt;
  final List<UserConsentDocument> documents;

  @override
  List<Object?> get props => [type, granted, recordedAt, documents];
}

/// Where one consent stood after one of its records: the latest record is
/// where it stands now, with the records before it in [earlier].
final class UserConsentState extends Equatable {
  const UserConsentState({
    required this.type,
    required this.granted,
    this.withdrawn = false,
    this.recordedAt,
    this.documents = const [],
    this.earlier = const [],
  });

  final UserConsentType type;
  final bool granted;

  /// Not given now, after it was given before.
  final bool withdrawn;

  /// The time of the record; null when the consent has none.
  final DateTime? recordedAt;

  /// The documents of the record.
  final List<UserConsentDocument> documents;

  /// The records before this one, the newest first.
  final List<UserConsentState> earlier;

  @override
  List<Object?> get props => [
    type,
    granted,
    withdrawn,
    recordedAt,
    documents,
    earlier,
  ];
}

/// A legal hold on the account (read-only here; Story 203.4 manages them).
final class UserLegalHold extends Equatable {
  const UserLegalHold({
    required this.holdId,
    required this.reason,
    required this.placedAt,
    required this.placedBy,
    this.releasedAt,
  });

  final String holdId;
  final String reason;
  final DateTime placedAt;
  final String placedBy;
  final DateTime? releasedAt;

  bool get isActive => releasedAt == null;

  @override
  List<Object?> get props => [holdId, reason, placedAt, placedBy, releasedAt];
}

/// Reputation and reliability as the server composed them (staff see the
/// reliability percent, which other users never see).
final class UserStats extends Equatable {
  const UserStats({
    required this.eventsCreated,
    required this.eventsHeld,
    required this.eventsAttended,
    required this.cancellations90d,
    required this.reliabilityConfirmationsCounted,
    required this.reliabilityRestricted,
    this.attendanceRatePercent,
    this.reliabilityPercent,
  });

  final int eventsCreated;
  final int eventsHeld;
  final int eventsAttended;
  final int cancellations90d;
  final int? attendanceRatePercent;
  final int? reliabilityPercent;
  final int reliabilityConfirmationsCounted;
  final bool reliabilityRestricted;

  @override
  List<Object?> get props => [
    eventsCreated,
    eventsHeld,
    eventsAttended,
    cancellations90d,
    attendanceRatePercent,
    reliabilityPercent,
    reliabilityConfirmationsCounted,
    reliabilityRestricted,
  ];
}

/// A staff view of one user (`AdminUserProfileResponse`). [phone] is set
/// only at [UserPrivacyLevel.full]; [consents] is empty at
/// [UserPrivacyLevel.basic] (R7, AC8).
final class UserProfile extends Equatable {
  const UserProfile({
    required this.userId,
    required this.level,
    required this.status,
    required this.signInMethods,
    required this.phoneVerified,
    required this.isCommercial,
    required this.createdAt,
    required this.stats,
    required this.legalHolds,
    required this.consents,
    this.displayName,
    this.phone,
    this.phoneLast4,
    this.statusUntil,
    this.statusReason,
    this.deletionDueOn,
    this.linkedCaseId,
    this.commercialSetBy,
  });

  final String userId;
  final UserPrivacyLevel level;

  /// Null for an erased account.
  final String? displayName;
  final AdminUserStatus status;
  final DateTime? statusUntil;
  final String? statusReason;

  /// The full E.164 phone; only with [UserPrivacyLevel.full].
  final String? phone;

  /// The last four digits, for the masked phone.
  final String? phoneLast4;
  final List<UserSignInMethod> signInMethods;
  final bool phoneVerified;
  final bool isCommercial;

  /// Who set the badge; null when it is not set.
  final UserCommercialSetBy? commercialSetBy;
  final DateTime createdAt;

  /// The day an account in deletion is erased, as the server sent it.
  final String? deletionDueOn;
  final UserStats stats;
  final List<UserLegalHold> legalHolds;
  final List<UserConsent> consents;

  /// The case that gave a moderator the `case_linked` view.
  final String? linkedCaseId;

  /// C1, C2 and C5, each with where it stands and its earlier records:
  /// [consents] is the history, so the latest record of a type is its current
  /// state.
  List<UserConsentState> get consentStates => [
    for (final type in UserConsentType.values) _stateOf(type),
  ];

  UserConsentState _stateOf(UserConsentType type) {
    final history = consents.where((consent) => consent.type == type).toList()
      ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
    final states = <UserConsentState>[];
    var given = false;
    for (final record in history) {
      given = given || record.granted;
      states.add(
        UserConsentState(
          type: type,
          granted: record.granted,
          withdrawn: !record.granted && given,
          recordedAt: record.recordedAt,
          documents: record.documents,
        ),
      );
    }
    if (states.isEmpty) return UserConsentState(type: type, granted: false);
    final current = states.removeLast();
    return UserConsentState(
      type: type,
      granted: current.granted,
      withdrawn: current.withdrawn,
      recordedAt: current.recordedAt,
      documents: current.documents,
      earlier: states.reversed.toList(),
    );
  }

  @override
  List<Object?> get props => [
    userId,
    level,
    displayName,
    status,
    statusUntil,
    statusReason,
    phone,
    phoneLast4,
    signInMethods,
    phoneVerified,
    isCommercial,
    commercialSetBy,
    createdAt,
    deletionDueOn,
    stats,
    legalHolds,
    consents,
    linkedCaseId,
  ];
}

/// A profile as the signed-in staff member may use it.
final class OpenedUserProfile extends Equatable {
  const OpenedUserProfile({
    required this.profile,
    required this.canApplyAction,
    this.canOpenDataRequests = false,
    this.canManageHolds = false,
    this.canSetCommercial = false,
    this.canOpenCases = false,
    this.canOpenEvents = false,
  });

  final UserProfile profile;

  /// Moderators, admins and super admins may start a moderation action;
  /// support is read-only (BRQ-13 4.2).
  final bool canApplyAction;

  /// Super admins, admins and support see the data-subject requests of the
  /// user; moderators do not (BRQ-13 4.2).
  final bool canOpenDataRequests;

  /// Super admins, admins and moderators place and release legal holds;
  /// support is read-only (BRQ-13 A11, 4.2).
  final bool canManageHolds;

  /// Super admins, admins and moderators set or clear the Commercial badge;
  /// support does not see the control (BRQ-02 S7, A11).
  final bool canSetCommercial;

  /// Whether a report row opens its case: the role has the moderation
  /// section (BRQ-13 S3 step 2).
  final bool canOpenCases;

  /// Whether an event row opens the event card: the role has the events
  /// section (BRQ-13 S3 step 2).
  final bool canOpenEvents;

  @override
  List<Object?> get props => [
    profile,
    canApplyAction,
    canOpenDataRequests,
    canManageHolds,
    canSetCommercial,
    canOpenCases,
    canOpenEvents,
  ];
}
