import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// The police reports staff recorded since the app started, shared by the
/// fake case data source (the case lists them) and the fake police report
/// data source (it writes them). Keys are case ids. A record is never
/// changed or removed (BRQ-13 R6). It stands in for the server's storage
/// until the reports backend exists.
@lazySingleton
class FakePoliceReports {
  final Map<String, List<AdminReportPoliceReport>> _byCase = {};

  /// The reports of [caseId], oldest first.
  List<AdminReportPoliceReport> of(String caseId) =>
      List.unmodifiable(_byCase[caseId] ?? const []);

  void add(AdminReportPoliceReport report) =>
      (_byCase[report.caseId] ??= []).add(report);
}
