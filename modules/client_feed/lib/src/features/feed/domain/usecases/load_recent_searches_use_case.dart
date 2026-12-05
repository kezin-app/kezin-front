import 'package:client_feed/src/features/feed/domain/repositories/recent_searches_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// The recent queries of the device, newest first, up to ten (BRQ-03 S4
/// step 1); none when they cannot be read.
@lazySingleton
class LoadRecentSearchesUseCase extends UseCase<List<String>, NoParams> {
  LoadRecentSearchesUseCase(this._repository);

  final RecentSearchesRepository _repository;

  @override
  FutureEither<List<String>> call(NoParams params) async {
    // The history is best effort: an unreadable one reads as empty.
    return Right((await _repository.read()).getOrElse(() => const []));
  }
}
