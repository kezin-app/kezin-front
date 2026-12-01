import 'package:admin_analytics/src/common/domain/entities/analytics_csv.dart';

/// Hands a CSV to the browser as a download (BRQ-13 S4 step 3, S8 step 5).
abstract interface class CsvFileSaver {
  Future<void> save(AnalyticsCsv csv);
}
