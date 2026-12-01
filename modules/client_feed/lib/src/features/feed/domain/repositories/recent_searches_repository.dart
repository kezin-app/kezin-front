/// The recent search queries on the device (BRQ-03 S4 step 1, R7): up to ten,
/// newest first, never sent to a server.
abstract interface class RecentSearchesRepository {
  /// The most queries kept.
  static const maxQueries = 10;

  Future<List<String>> read();

  /// Puts [query] first and drops the oldest beyond [maxQueries]; the same
  /// query typed with other letter case is kept once.
  Future<List<String>> add(String query);

  Future<List<String>> remove(String query);

  Future<List<String>> clear();
}
