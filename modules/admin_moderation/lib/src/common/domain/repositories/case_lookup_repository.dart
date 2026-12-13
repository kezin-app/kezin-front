import 'package:core/core.dart';

/// Looks a case up without loading it. The `case` feature implements it.
abstract interface class CaseLookupRepository {
  /// The id of the case with [caseNumber], or null when the list has none.
  FutureEither<String?> findCaseId(String caseNumber);
}
