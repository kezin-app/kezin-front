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
}
