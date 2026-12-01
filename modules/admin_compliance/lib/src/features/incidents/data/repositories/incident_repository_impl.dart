import 'package:admin_api/admin_api.dart';
import 'package:admin_compliance/src/common/domain/entities/log_page.dart';
import 'package:admin_compliance/src/features/incidents/data/datasources/incident_remote_data_source.dart';
import 'package:admin_compliance/src/features/incidents/data/mappers/incident_mapper.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/domain/repositories/incident_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: IncidentRepository)
class IncidentRepositoryImpl implements IncidentRepository {
  IncidentRepositoryImpl(this._remoteDataSource);

  final IncidentRemoteDataSource _remoteDataSource;

  @override
  FutureEither<LogPage<IncidentSummary>> list(IncidentListQuery query) async {
    final source = '$runtimeType.list';
    try {
      final response = await _remoteDataSource.list(
        pageNumber: query.page,
        limit: IncidentRules.pageSize,
        sortingMethod: query.ascending
            ? AdminUsersListAccountDeletionsSortingMethod.asc
            : AdminUsersListAccountDeletionsSortingMethod.desc,
        sortKey: query.sortKey.value,
        status: switch (query.status) {
          final value? => AdminIncidentStatus.fromJson(value.value),
          null => null,
        },
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<Incident> create(RegisterIncidentRequest request) async {
    final source = '$runtimeType.create';
    try {
      final response = await _remoteDataSource.create(
        AdminIncidentCreateRequest(
          title: request.title,
          description: request.description,
          discoveredAt: request.discoveredAt.toUtc(),
          responsiblePerson: request.responsiblePerson,
          systems: request.systems,
          dataCategories: request.dataCategories,
          subjectsCountEstimate: request.subjectsCountEstimate,
          consequences: request.consequences,
        ),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<Incident> get(String incidentId) async {
    final source = '$runtimeType.get';
    try {
      return Right((await _remoteDataSource.get(incidentId)).toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<Incident> recordStep(
    String incidentId,
    RecordStepRequest request,
  ) async {
    final source = '$runtimeType.recordStep';
    try {
      final response = await _remoteDataSource.recordStep(
        incidentId,
        AdminIncidentStepCreateRequest(
          kind: AdminIncidentStepCreateRequestKind.fromJson(
            request.kind.value,
          ),
          doneAt: request.doneAt.toUtc(),
          note: request.note,
          evidenceRef: request.evidenceRef,
          classification: switch (request.classification) {
            final value? => AdminIncidentClassification.fromJson(value.value),
            null => null,
          },
        ),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<AuthorityNotice> authorityNotice(String incidentId) async {
    final source = '$runtimeType.authorityNotice';
    try {
      final response = await _remoteDataSource.authorityNotice(incidentId);
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<Incident> notifyUsers(
    String incidentId,
    NotifyUsersRequest request,
  ) async {
    final source = '$runtimeType.notifyUsers';
    try {
      final response = await _remoteDataSource.notifyUsers(
        incidentId,
        AdminIncidentUserNoticeRequest(
          audience: AdminIncidentUserNoticeRequestAudience.fromJson(
            request.audience.value,
          ),
          userIds: request.userIds,
          channels: [
            AdminIncidentUserNoticeRequestChannelsItem.inApp,
            AdminIncidentUserNoticeRequestChannelsItem.push,
            if (request.sms) AdminIncidentUserNoticeRequestChannelsItem.sms,
          ],
          texts: AdminIncidentNoticeTexts(
            ru: request.textRu,
            kk: request.textKk,
            en: request.textEn,
          ),
        ),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<Incident> close(
    String incidentId,
    CloseIncidentRequest request,
  ) async {
    final source = '$runtimeType.close';
    try {
      final response = await _remoteDataSource.close(
        incidentId,
        AdminIncidentCloseRequest(
          rootCause: request.rootCause,
          fix: request.fix,
          notBreachJustification: request.notBreachJustification,
        ),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
