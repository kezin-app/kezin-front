import 'package:client_feed/src/features/feed/domain/repositories/recent_searches_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Removes one recent query and returns the rest (BRQ-03 S4 step 1).
@lazySingleton
class RemoveRecentSearchUseCase extends UseCase<List<String>, String> {
  RemoveRecentSearchUseCase(this._repository);

  final RecentSearchesRepository _repository;

  @override
  FutureEither<List<String>> call(String params) async {
    // The history is best effort: an unreadable one reads as empty.
    return Right((await _repository.remove(params)).getOrElse(() => const []));
  }
}
