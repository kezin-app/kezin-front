import 'package:core/core.dart';

/// The recent search queries on the device (BRQ-03 S4 step 1, R7): up to ten,
/// newest first, never sent to a server. A storage error is a failure,
/// never a throw; every change answers the queries kept.
abstract interface class RecentSearchesRepository {
  /// The most queries kept.
  static const maxQueries = 10;

  FutureEither<List<String>> read();

  /// Puts [query] first and drops the oldest beyond [maxQueries]; the same
  /// query typed with other letter case is kept once.
  FutureEither<List<String>> add(String query);

  FutureEither<List<String>> remove(String query);

  FutureEither<List<String>> clear();
}
