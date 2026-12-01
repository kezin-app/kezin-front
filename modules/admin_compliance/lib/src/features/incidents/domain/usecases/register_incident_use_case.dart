import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_compliance/src/common/domain/analytics/compliance_events.dart';
import 'package:admin_compliance/src/common/domain/entities/log_filter_rules.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/repositories/incident_repository.dart';
import 'package:admin_compliance/src/features/incidents/domain/usecases/incident_access.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

/// Registers a security incident and starts the countdown (BRQ-13 S5 steps
/// 1-2, R10, A14, AC11). Super admin and admin only. The texts are trimmed
/// and checked against the contract's limits before any request, a shape
/// refusal is `VALIDATION_ERROR`; a discovery time after now is refused as
/// `INCIDENT_DISCOVERED_IN_FUTURE`, the code the server gives. The authority
/// deadline is the server's: it is never computed here.
@lazySingleton
class RegisterIncidentUseCase
    extends UseCase<Incident, RegisterIncidentRequest> {
  RegisterIncidentUseCase(this._repository, this._session)
    : _now = DateTime.now;

  @visibleForTesting
  RegisterIncidentUseCase.withClock(
    this._repository,
    this._session,
    this._now,
  );

  final IncidentRepository _repository;
  final AdminStaffSessionContract _session;
  final DateTime Function() _now;

  @override
  FutureEither<Incident> call(RegisterIncidentRequest params) async {
    final source = '$runtimeType.call';
    final refusal = IncidentAccess.refusal(_session.currentStaff, source);
    if (refusal != null) return Left(refusal);

    final title = params.title.trim();
    final description = params.description.trim();
    final responsible = params.responsiblePerson.trim();
    final systems = _items(params.systems);
    final categories = _items(params.dataCategories);
    final consequences = LogFilterRules.text(params.consequences);
    final subjects = params.subjectsCountEstimate;
    final invalid =
        title.length < IncidentRules.titleMin ||
        title.length > IncidentRules.titleMax ||
        description.length < IncidentRules.descriptionMin ||
        description.length > IncidentRules.descriptionMax ||
        responsible.length < IncidentRules.responsibleMin ||
        responsible.length > IncidentRules.responsibleMax ||
        systems.isEmpty ||
        systems.any((item) => item.length > IncidentRules.itemMax) ||
        categories.any((item) => item.length > IncidentRules.itemMax) ||
        (consequences != null &&
            consequences.length > IncidentRules.consequencesMax) ||
        (subjects != null && subjects < 0);
    if (invalid) return Left(LogFilterRules.invalid(source));
    if (params.discoveredAt.isAfter(_now())) {
      return Left(
        AdminApiFailure(
          source: source,
          statusCode: 422,
          errorCode: 'INCIDENT_DISCOVERED_IN_FUTURE',
          details: const FailureDetails(statusCode: 422),
        ),
      );
    }
    final result = await _repository.create(
      RegisterIncidentRequest(
        title: title,
        description: description,
        discoveredAt: params.discoveredAt,
        responsiblePerson: responsible,
        systems: systems,
        dataCategories: categories,
        subjectsCountEstimate: subjects,
        consequences: consequences,
      ),
    );
    return trackComplianceResult(
      'register_incident',
      result,
      properties: {
        'systems': systems.length,
        'data_categories': categories.length,
        'has_estimate': subjects != null,
      },
    );
  }

  static List<String> _items(List<String> values) => [
    for (final value in values)
      if (value.trim().isNotEmpty) value.trim(),
  ];
}
