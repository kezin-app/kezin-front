import 'package:admin_api/admin_api.dart' as api;
import 'package:admin_compliance/src/common/domain/entities/log_page.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';

T _byValue<T extends Enum>(
  List<T> values,
  String Function(T) valueOf,
  String json,
) => values.firstWhere((item) => valueOf(item) == json);

IncidentStatus _status(api.AdminIncidentStatus status) =>
    _byValue(IncidentStatus.values, (s) => s.value, status.toJson());

IncidentClassification _classification(
  api.AdminIncidentClassification classification,
) => _byValue(
  IncidentClassification.values,
  (c) => c.value,
  classification.toJson(),
);

extension IncidentStaffMapper on api.AdminIncidentStaffRef {
  IncidentStaff toEntity() =>
      IncidentStaff(userId: userId, displayName: displayName);
}

extension IncidentSummaryMapper on api.AdminIncidentSummary {
  IncidentSummary toEntity() => IncidentSummary(
    incidentId: incidentId,
    number: incidentNumber,
    status: _status(status),
    classification: _classification(classification),
    discoveredAt: discoveredAt,
    authorityDueAt: authorityDueAt,
    isAuthorityOverdue: isAuthorityOverdue,
    title: title,
    closedAt: closedAt,
  );
}

extension IncidentPageMapper on api.AdminIncidentPageResponse {
  LogPage<IncidentSummary> toEntity() => LogPage(
    items: [for (final item in items) item.toEntity()],
    page: pagination.page,
    totalPages: pagination.totalPages < 1 ? 1 : pagination.totalPages,
    totalItems: pagination.totalItems,
  );
}

extension IncidentStepMapper on api.AdminIncidentStep {
  IncidentStep toEntity() => IncidentStep(
    stepId: stepId,
    kind: _byValue(IncidentStepKind.values, (k) => k.value, kind.toJson()),
    doneAt: doneAt,
    note: note,
    evidenceRef: evidenceRef,
    classification: switch (classification) {
      final value? => _classification(value),
      null => null,
    },
    recordedBy: recordedBy.toEntity(),
    recordedAt: recordedAt,
  );
}

extension IncidentNoticeMapper on api.AdminIncidentUserNotice {
  IncidentUserNotice toEntity() => IncidentUserNotice(
    noticeId: noticeId,
    audience: _byValue(
      IncidentNoticeAudience.values,
      (a) => a.value,
      audience.toJson(),
    ),
    recipientsCount: recipientsCount,
    channels: [
      for (final channel in channels)
        _byValue(
          IncidentNoticeChannel.values,
          (c) => c.value,
          channel.toJson(),
        ),
    ],
    sentAt: sentAt,
    sentBy: sentBy.toEntity(),
  );
}

extension IncidentMapper on api.AdminIncidentResponse {
  Incident toEntity() => Incident(
    summary: IncidentSummary(
      incidentId: incidentId,
      number: incidentNumber,
      status: _status(status),
      classification: _classification(classification),
      discoveredAt: discoveredAt,
      authorityDueAt: authorityDueAt,
      isAuthorityOverdue: isAuthorityOverdue,
      title: title,
      closedAt: closedAt,
    ),
    description: description,
    registeredAt: registeredAt,
    registeredBy: registeredBy.toEntity(),
    responsiblePerson: responsiblePerson,
    systems: systems,
    dataCategories: dataCategories,
    subjectsCountEstimate: subjectsCountEstimate,
    consequences: consequences,
    alerted75At: alerted75At,
    authorityNotifiedAt: authorityNotifiedAt,
    usersNotifiedAt: usersNotifiedAt,
    checklist: [
      for (final item in checklist)
        IncidentChecklistItem(
          kind: _byValue(
            IncidentStepKind.values,
            (k) => k.value,
            item.kind.toJson(),
          ),
          done: item.done,
          doneAt: item.doneAt,
        ),
    ],
    steps: [for (final step in steps) step.toEntity()],
    userNotices: [for (final notice in userNotices) notice.toEntity()],
    rootCause: rootCause,
    fix: fix,
    notBreachJustification: notBreachJustification,
    closedBy: closedBy?.toEntity(),
  );
}

extension AuthorityNoticeMapper on api.AdminIncidentAuthorityNoticeResponse {
  AuthorityNotice toEntity() => AuthorityNotice(
    incidentId: incidentId,
    operatorName: operatorName,
    operatorContact: operatorContact,
    ru: texts.ru,
    kk: texts.kk,
    generatedAt: generatedAt,
  );
}
