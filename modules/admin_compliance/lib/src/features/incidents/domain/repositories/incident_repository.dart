import 'package:admin_compliance/src/common/domain/entities/log_page.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:core/core.dart';

abstract interface class IncidentRepository {
  /// `admin_incidents_list_incidents`.
  FutureEither<LogPage<IncidentSummary>> list(IncidentListQuery query);

  /// `admin_incidents_create_incident`.
  FutureEither<Incident> create(RegisterIncidentRequest request);

  /// `admin_incidents_get_incident`.
  FutureEither<Incident> get(String incidentId);

  /// `admin_incidents_record_step`: the updated incident.
  FutureEither<Incident> recordStep(
    String incidentId,
    RecordStepRequest request,
  );

  /// `admin_incidents_get_authority_notice`.
  FutureEither<AuthorityNotice> authorityNotice(String incidentId);

  /// `admin_incidents_notify_users`: the updated incident.
  FutureEither<Incident> notifyUsers(
    String incidentId,
    NotifyUsersRequest request,
  );

  /// `admin_incidents_close_incident`: the closed incident.
  FutureEither<Incident> close(String incidentId, CloseIncidentRequest request);
}
