import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';

import 'log_fixtures.dart';

const registrar = IncidentStaff(
  userId: 'a0000000-0000-4000-8000-000000000001',
  displayName: 'Aigerim Admin',
);

IncidentSummary incidentSummary({
  String id = '10000000-0000-4000-8000-000000000011',
  String number = 'INC-2026-011',
  String title = 'Backup on a public bucket',
  IncidentStatus status = IncidentStatus.open,
  IncidentClassification classification = IncidentClassification.undetermined,
  bool overdue = false,
  Duration due = const Duration(hours: 5),
  DateTime? closedAt,
}) => IncidentSummary(
  incidentId: id,
  number: number,
  status: status,
  classification: classification,
  discoveredAt: fixtureNow.subtract(const Duration(hours: 19)),
  authorityDueAt: fixtureNow.add(due),
  isAuthorityOverdue: overdue,
  title: title,
  closedAt: closedAt,
);

/// A checklist with the first [done] steps done.
List<IncidentChecklistItem> checklist({int done = 0}) => [
  for (final (index, kind) in IncidentStepKind.checklist.indexed)
    IncidentChecklistItem(
      kind: kind,
      done: index < done,
      doneAt: index < done
          ? fixtureNow.subtract(Duration(hours: 10 - index))
          : null,
    ),
];

IncidentStep step({
  String id = 'step-1',
  IncidentStepKind kind = IncidentStepKind.contain,
  String? note,
  String? evidence,
  IncidentClassification? classification,
}) => IncidentStep(
  stepId: id,
  kind: kind,
  doneAt: fixtureNow.subtract(const Duration(hours: 8)),
  note: note,
  evidenceRef: evidence,
  classification: classification,
  recordedBy: registrar,
  recordedAt: fixtureNow.subtract(const Duration(hours: 7)),
);

Incident incident({
  IncidentSummary? summary,
  DateTime? alerted75At,
  DateTime? authorityNotifiedAt,
  String? consequences = 'Customer e-mails could be read.',
  List<IncidentChecklistItem>? checklist,
  List<IncidentStep> steps = const [],
  List<IncidentUserNotice> userNotices = const [],
  String? rootCause,
  String? fix,
  String? notBreachJustification,
  IncidentStaff? closedBy,
}) => Incident(
  summary: summary ?? incidentSummary(),
  description: 'A backup file was reachable without sign-in.',
  registeredAt: fixtureNow.subtract(const Duration(hours: 18)),
  registeredBy: registrar,
  responsiblePerson: 'Aigerim Admin',
  systems: const ['Mobile API', 'Backups'],
  dataCategories: const ['E-mail'],
  subjectsCountEstimate: 120,
  consequences: consequences,
  alerted75At: alerted75At,
  authorityNotifiedAt: authorityNotifiedAt,
  usersNotifiedAt: null,
  checklist: checklist ?? const [],
  steps: steps,
  userNotices: userNotices,
  rootCause: rootCause,
  fix: fix,
  notBreachJustification: notBreachJustification,
  closedBy: closedBy,
);

RegisterIncidentRequest registerRequest({
  String title = 'Backup on a public bucket',
  String description = 'A backup file was reachable without sign-in.',
  DateTime? discoveredAt,
  String responsible = 'Aigerim Admin',
  List<String> systems = const ['Mobile API'],
  List<String> categories = const ['E-mail'],
  int? subjects = 120,
  String? consequences,
}) => RegisterIncidentRequest(
  title: title,
  description: description,
  discoveredAt: discoveredAt ?? fixtureNow.subtract(const Duration(hours: 2)),
  responsiblePerson: responsible,
  systems: systems,
  dataCategories: categories,
  subjectsCountEstimate: subjects,
  consequences: consequences,
);
