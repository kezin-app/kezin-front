import 'package:client_plans/src/features/my_events/data/datasources/plans_remote_data_source.dart';
import 'package:client_plans/src/features/my_events/data/mappers/plan_item_mapper.dart';
import 'package:client_plans/src/features/my_events/domain/entities/plan_item.dart';
import 'package:client_plans/src/features/my_events/domain/repositories/plans_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: PlansRepository)
class PlansRepositoryImpl implements PlansRepository {
  PlansRepositoryImpl(this._remote);

  final PlansRemoteDataSource _remote;
  final Map<PlanSection, List<PlanItem>> _cache = {};

  @override
  Either<Failure, List<PlanItem>?> cached(PlanSection section) =>
      Right(_cache[section]);

  @override
  FutureEither<List<PlanItem>> listMyEvents(PlanSection section) async {
    try {
      final page = await _remote.listMyEvents(section.name);
      final items = [for (final item in page.items) item.toEntity()];
      _cache[section] = items;
      return Right(items);
    } on Object catch (error) {
      if (error is Exception) {
        return Left(await error.toFailure(source: '$runtimeType.listMyEvents'));
      }
      // A response that does not match the contract.
      return Left(InvalidResponseFailure(source: '$runtimeType.listMyEvents'));
    }
  }
}
