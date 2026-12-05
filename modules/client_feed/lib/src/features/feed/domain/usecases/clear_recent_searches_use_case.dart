import 'package:client_feed/src/features/feed/domain/repositories/recent_searches_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Forgets all recent queries: "Clear history" (BRQ-03 S4 step 1).
@lazySingleton
class ClearRecentSearchesUseCase extends UseCase<List<String>, NoParams> {
  ClearRecentSearchesUseCase(this._repository);

  final RecentSearchesRepository _repository;

  @override
  FutureEither<List<String>> call(NoParams params) async {
    // The history is best effort: an unreadable one reads as empty.
    return Right((await _repository.clear()).getOrElse(() => const []));
  }
}
