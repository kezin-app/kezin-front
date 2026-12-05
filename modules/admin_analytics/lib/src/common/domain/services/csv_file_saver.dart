import 'package:admin_analytics/src/common/domain/entities/analytics_csv.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Hands a CSV to the browser as a download (BRQ-13 S4 step 3, S8 step 5).
abstract interface class CsvFileSaver {
  /// A browser that cannot save the file is a failure.
  FutureEither<Unit> save(AnalyticsCsv csv);
}
