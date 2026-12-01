import 'package:client_feed/src/features/feed/domain/repositories/recent_searches_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Keeps a query that led to an event in the recent searches (BRQ-03 S4
/// step 1); never fails the caller.
@lazySingleton
class RememberSearchUseCase extends UseCase<Unit, String> {
  RememberSearchUseCase(this._repository);

  final RecentSearchesRepository _repository;

  @override
  FutureEither<Unit> call(String params) async {
    try {
      await _repository.add(params);
    } on Object {
      // The history is best effort.
    }
    return const Right(unit);
  }
}
