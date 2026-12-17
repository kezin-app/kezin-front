import 'package:equatable/equatable.dart';

/// Where an incident stands (BRQ-13 4.6 Incident, `AdminIncidentStatus`).
/// The server moves it; the client never does.
enum IncidentStatus {
  open('open'),
  contained('contained'),
  authorityNotified('authority_notified'),
  usersNotified('users_notified'),
  remediated('remediated'),
  closed('closed');

  const IncidentStatus(this.value);

  final String value;
}

/// What the assessment found (`AdminIncidentClassification`, BRQ-13 A14).
enum IncidentClassification {
  undetermined('undetermined'),
  personalDataBreach('personal_data_breach'),
  notPersonalDataBreach('not_personal_data_breach');

  const IncidentClassification(this.value);

  final String value;
}

/// The steps of the checklist and of the step log (`AdminIncidentStepKind`,
/// BRQ-13 S5 step 2). [note] only appears in the log: a remark or a
/// correction of an earlier entry (R6).
enum IncidentStepKind {
  contain('contain'),
  assess('assess'),
  notifyAuthority('notify_authority'),
  notifyUsers('notify_users'),
  remediate('remediate'),
  document('document'),
  note('note');

  const IncidentStepKind(this.value);

  final String value;

  /// The six steps of the checklist, in order.
  static const checklist = [
    contain,
    assess,
    notifyAuthority,
    notifyUsers,
    remediate,
    document,
  ];
}

/// Who a user notice went to (`AdminIncidentUserNotice.audience`).
enum IncidentNoticeAudience {
  listedUsers('listed_users'),
  allActiveUsers('all_active_users');

  const IncidentNoticeAudience(this.value);

  final String value;
}

/// How a user notice was sent (BRQ-13 AC11).
enum IncidentNoticeChannel {
  inApp('in_app'),
  push('push'),
  sms('sms');

  const IncidentNoticeChannel(this.value);

  final String value;
}

/// The columns the list sorts by (`admin_incidents_list_incidents`).
enum IncidentSortKey {
  discoveredAt('discovered_at'),
  authorityDueAt('authority_due_at');

  const IncidentSortKey(this.value);

  final String value;
}

/// The person behind an entry (`AdminIncidentStaffRef`).
final class IncidentStaff extends Equatable {
  const IncidentStaff({required this.userId, required this.displayName});

  final String userId;
  final String displayName;

  @override
  List<Object?> get props => [userId, displayName];
}

/// One row of the incident list. Every time and the overdue flag come from
/// the server (BRQ-13 R10, NFR-11); nothing here is computed on the client.
final class IncidentSummary extends Equatable {
  const IncidentSummary({
    required this.incidentId,
    required this.number,
    required this.status,
    required this.classification,
    required this.discoveredAt,
    required this.authorityDueAt,
    required this.isAuthorityOverdue,
    required this.title,
    this.closedAt,
  });

  final String incidentId;

  /// `INC-2026-001`.
  final String number;
  final IncidentStatus status;
  final IncidentClassification classification;
  final DateTime discoveredAt;

  /// The legal deadline to tell the authorized body: discovery time plus one
  /// working day (BRQ-13 S5, AC11).
  final DateTime authorityDueAt;
  final bool isAuthorityOverdue;
  final String title;
  final DateTime? closedAt;

  @override
  List<Object?> get props => [
    incidentId,
    number,
    status,
    classification,
    discoveredAt,
    authorityDueAt,
    isAuthorityOverdue,
    title,
    closedAt,
  ];
}

/// One entry of the step log: appended, never changed (BRQ-13 R6).
final class IncidentStep extends Equatable {
  const IncidentStep({
    required this.stepId,
    required this.kind,
    required this.doneAt,
    required this.recordedBy,
    required this.recordedAt,
    this.note,
    this.evidenceRef,
    this.classification,
  });

  final String stepId;
  final IncidentStepKind kind;
  final DateTime doneAt;
  final String? note;
  final String? evidenceRef;
  final IncidentClassification? classification;
  final IncidentStaff recordedBy;
  final DateTime recordedAt;

  @override
  List<Object?> get props => [
    stepId,
    kind,
    doneAt,
    note,
    evidenceRef,
    classification,
    recordedBy,
    recordedAt,
  ];
}

/// One line of the checklist.
final class IncidentChecklistItem extends Equatable {
  const IncidentChecklistItem({
    required this.kind,
    required this.done,
    this.doneAt,
  });

  final IncidentStepKind kind;
  final bool done;
  final DateTime? doneAt;

  @override
  List<Object?> get props => [kind, done, doneAt];
}

/// A notice sent to users (`AdminIncidentUserNotice`).
final class IncidentUserNotice extends Equatable {
  const IncidentUserNotice({
    required this.noticeId,
    required this.audience,
    required this.recipientsCount,
    required this.channels,
    required this.sentAt,
    required this.sentBy,
  });

  final String noticeId;
  final IncidentNoticeAudience audience;
  final int recipientsCount;
  final List<IncidentNoticeChannel> channels;
  final DateTime sentAt;
  final IncidentStaff sentBy;

  @override
  List<Object?> get props => [
    noticeId,
    audience,
    recipientsCount,
    channels,
    sentAt,
    sentBy,
  ];
}

/// One page of the list.
final class IncidentListQuery extends Equatable {
  const IncidentListQuery({
    this.page = 1,
    this.status,
    this.sortKey = IncidentSortKey.discoveredAt,
    this.ascending = false,
  });

  /// 1-based.
  final int page;

  /// Null lists every status.
  final IncidentStatus? status;
  final IncidentSortKey sortKey;
  final bool ascending;

  @override
  List<Object?> get props => [page, status, sortKey, ascending];
}

/// One incident (`AdminIncidentResponse`).
final class Incident extends Equatable {
  const Incident({
    required this.summary,
    required this.description,
    required this.registeredAt,
    required this.registeredBy,
    required this.responsiblePerson,
    required this.systems,
    required this.dataCategories,
    required this.subjectsCountEstimate,
    required this.consequences,
    required this.alerted75At,
    required this.authorityNotifiedAt,
    required this.usersNotifiedAt,
    this.checklist = const [],
    this.steps = const [],
    this.userNotices = const [],
    this.rootCause,
    this.fix,
    this.notBreachJustification,
    this.closedBy,
  });

  final IncidentSummary summary;
  final String description;
  final DateTime registeredAt;
  final IncidentStaff registeredBy;
  final String responsiblePerson;
  final List<String> systems;
  final List<String> dataCategories;
  final int? subjectsCountEstimate;
  final String? consequences;

  /// When the countdown reached 75 % without the authority notified and the
  /// staff alert was raised (BRQ-13 A14); null before that.
  final DateTime? alerted75At;
  final DateTime? authorityNotifiedAt;
  final DateTime? usersNotifiedAt;

  /// The six steps with their state, in order.
  final List<IncidentChecklistItem> checklist;

  /// The step log, oldest first.
  final List<IncidentStep> steps;
  final List<IncidentUserNotice> userNotices;
  final String? rootCause;
  final String? fix;
  final String? notBreachJustification;
  final IncidentStaff? closedBy;

  String get incidentId => summary.incidentId;

  /// Whether the incident is closed: nothing can change it any more (R6).
  bool get isClosed => summary.status == IncidentStatus.closed;

  /// The checklist steps still open that the closing needs (BRQ-13 S5 step 4,
  /// A14): an unassessed incident needs its assessment; a personal-data
  /// breach needs both notifications and the remediation; an incident that
  /// is not a breach needs no notification. Used to explain a refusal of the
  /// server (`INCIDENT_STEPS_INCOMPLETE`); the server decides.
  List<IncidentStepKind> get stepsMissingToClose {
    final required = switch (summary.classification) {
      IncidentClassification.undetermined => const [IncidentStepKind.assess],
      IncidentClassification.personalDataBreach => const [
        IncidentStepKind.notifyAuthority,
        IncidentStepKind.notifyUsers,
        IncidentStepKind.remediate,
      ],
      IncidentClassification.notPersonalDataBreach =>
        const <IncidentStepKind>[],
    };
    return [
      for (final kind in required)
        if (!checklist.any((item) => item.kind == kind && item.done)) kind,
    ];
  }

  @override
  List<Object?> get props => [
    summary,
    description,
    registeredAt,
    registeredBy,
    responsiblePerson,
    systems,
    dataCategories,
    subjectsCountEstimate,
    consequences,
    alerted75At,
    authorityNotifiedAt,
    usersNotifiedAt,
    checklist,
    steps,
    userNotices,
    rootCause,
    fix,
    notBreachJustification,
    closedBy,
  ];
}

/// What staff type to register an incident (BRQ-13 S5 step 1).
final class RegisterIncidentRequest extends Equatable {
  const RegisterIncidentRequest({
    required this.title,
    required this.description,
    required this.discoveredAt,
    required this.responsiblePerson,
    required this.systems,
    this.dataCategories = const [],
    this.subjectsCountEstimate,
    this.consequences,
  });

  final String title;
  final String description;
  final DateTime discoveredAt;
  final String responsiblePerson;
  final List<String> systems;
  final List<String> dataCategories;
  final int? subjectsCountEstimate;
  final String? consequences;

  @override
  List<Object?> get props => [
    title,
    description,
    discoveredAt,
    responsiblePerson,
    systems,
    dataCategories,
    subjectsCountEstimate,
    consequences,
  ];
}

/// The limits of `AdminIncidentCreateRequest`, checked before any request.
abstract final class IncidentRules {
  static const titleMin = 3;
  static const titleMax = 200;
  static const descriptionMin = 10;
  static const descriptionMax = 4000;
  static const responsibleMin = 2;
  static const responsibleMax = 200;
  static const itemMax = 100;
  static const consequencesMax = 4000;
  static const pageSize = 25;
}

/// What staff type to record a step or a note (BRQ-13 S5 step 3).
/// [IncidentStepKind.notifyUsers] is never recorded this way: sending the
/// notice records it.
final class RecordStepRequest extends Equatable {
  const RecordStepRequest({
    required this.kind,
    required this.doneAt,
    this.note,
    this.evidenceRef,
    this.classification,
  });

  final IncidentStepKind kind;
  final DateTime doneAt;
  final String? note;
  final String? evidenceRef;

  /// Required with [IncidentStepKind.assess].
  final IncidentClassification? classification;

  @override
  List<Object?> get props => [
    kind,
    doneAt,
    note,
    evidenceRef,
    classification,
  ];
}

/// The notice to the authorized body, prefilled by the server in Russian and
/// Kazakh (BRQ-13 R10, doc 10). Staff send it outside the app.
final class AuthorityNotice extends Equatable {
  const AuthorityNotice({
    required this.incidentId,
    required this.operatorName,
    required this.operatorContact,
    required this.ru,
    required this.kk,
    required this.generatedAt,
  });

  final String incidentId;
  final String operatorName;
  final String operatorContact;
  final String ru;
  final String kk;
  final DateTime generatedAt;

  @override
  List<Object?> get props => [
    incidentId,
    operatorName,
    operatorContact,
    ru,
    kk,
    generatedAt,
  ];
}

/// The notice to affected users (BRQ-13 S5 step 3, R10, AC11). It always
/// goes in-app and by push; [sms] adds an SMS.
final class NotifyUsersRequest extends Equatable {
  const NotifyUsersRequest({
    required this.audience,
    required this.textRu,
    required this.textKk,
    required this.textEn,
    this.userIds = const [],
    this.sms = false,
  });

  final IncidentNoticeAudience audience;

  /// The listed users; empty for all active users.
  final List<String> userIds;
  final bool sms;
  final String textRu;
  final String textKk;
  final String textEn;

  @override
  List<Object?> get props => [audience, userIds, sms, textRu, textKk, textEn];
}

/// The limits of the step and notice requests.
abstract final class IncidentStepRules {
  static const noteMax = 4000;
  static const evidenceMax = 500;
  static const noticeTextMax = 1000;
  static const userIdsMax = 100000;
}

/// What staff type to close an incident (BRQ-13 S5 step 4, A14).
final class CloseIncidentRequest extends Equatable {
  const CloseIncidentRequest({
    required this.rootCause,
    required this.fix,
    this.notBreachJustification,
  });

  final String rootCause;
  final String fix;

  /// Required for an incident assessed as not a personal-data breach.
  final String? notBreachJustification;

  @override
  List<Object?> get props => [rootCause, fix, notBreachJustification];
}

/// The limits of `AdminIncidentCloseRequest`.
abstract final class IncidentCloseRules {
  static const textMin = 5;
  static const textMax = 4000;
}
