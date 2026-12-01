import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/log_filter_rules.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/repositories/incident_repository.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/incident_access.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class NotifyIncidentUsersParams extends Equatable {
  const NotifyIncidentUsersParams({
    required this.incidentId,
    required this.request,
  });

  final String incidentId;
  final NotifyUsersRequest request;

  @override
  List<Object?> get props => [incidentId, request];
}

/// Sends the notice to the affected users, in-app and by push, and by SMS
/// when chosen, and records the "notify users" step (BRQ-13 S5 step 3, R10,
/// AC11; Q-NOTIFICATIONS-2). Super admin and admin only. Before any request
/// it refuses a text of the three languages that is blank
/// (`INCIDENT_NOTICE_TEXT_MISSING`), a text over 1000 characters, and a
/// listed audience without identifiers or with something that is not an
/// identifier (`VALIDATION_ERROR`). For all active users the identifiers are
/// not sent. The screen asks for a confirmation before it calls this.
@lazySingleton
class NotifyIncidentUsersUseCase
    extends UseCase<Incident, NotifyIncidentUsersParams> {
  NotifyIncidentUsersUseCase(this._repository, this._session);

  final IncidentRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<Incident> call(NotifyIncidentUsersParams params) async {
    final source = '$runtimeType.call';
    final refusal = IncidentAccess.refusal(_session.currentStaff, source);
    if (refusal != null) return Left(refusal);

    final request = params.request;
    final texts = [
      request.textRu.trim(),
      request.textKk.trim(),
      request.textEn.trim(),
    ];
    if (texts.any((text) => text.isEmpty)) {
      return Left(
        IncidentAccess.refused(source, 422, 'INCIDENT_NOTICE_TEXT_MISSING'),
      );
    }
    final ids = {
      for (final id in request.userIds)
        if (id.trim().isNotEmpty) id.trim(),
    }.toList();
    final listed = request.audience == IncidentNoticeAudience.listedUsers;
    if (texts.any((text) => text.length > IncidentStepRules.noticeTextMax) ||
        (listed && ids.isEmpty) ||
        ids.length > IncidentStepRules.userIdsMax ||
        ids.any((id) => !LogFilterRules.isUuidOrEmpty(id))) {
      return Left(IncidentAccess.refused(source, 422, 'VALIDATION_ERROR'));
    }
    final result = await _repository.notifyUsers(
      params.incidentId,
      NotifyUsersRequest(
        audience: request.audience,
        userIds: listed ? ids : const [],
        sms: request.sms,
        textRu: texts[0],
        textKk: texts[1],
        textEn: texts[2],
      ),
    );
    return trackComplianceResult(
      'notify_incident_users',
      result,
      properties: {'audience': request.audience.value, 'sms': request.sms},
    );
  }
}
