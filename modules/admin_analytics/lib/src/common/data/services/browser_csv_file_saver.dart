import 'package:admin_analytics/src/common/data/services/csv_download.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_csv.dart';
import 'package:admin_analytics/src/common/domain/services/csv_file_saver.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: CsvFileSaver)
class BrowserCsvFileSaver implements CsvFileSaver {
  const BrowserCsvFileSaver();

  @override
  FutureEither<Unit> save(AnalyticsCsv csv) async {
    try {
      await downloadCsv(fileName: csv.fileName, content: csv.content);
      return const Right(unit);
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.save'));
    }
  }
}
