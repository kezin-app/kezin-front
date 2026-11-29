import 'package:admin_api/admin_api.dart';
import 'package:injectable/injectable.dart';

/// A case staff registered by hand since the app started, with the fields
/// the queue item has no place for.
class FakeRegisteredCase {
  const FakeRegisteredCase({
    required this.item,
    required this.description,
    required this.reporterEmail,
    required this.targetId,
  });

  final AdminReportQueueItem item;
  final String description;

  /// Set for a guest complaint only.
  final String? reporterEmail;
  final String? targetId;
}

/// The cases staff registered, shared by the fake queue (a registered case
/// enters it) and the fake case data source (it can be opened) and written
/// by the fake registration data source. It stands in for the server's
/// storage until the reports backend exists.
@lazySingleton
class FakeRegisteredCases {
  final List<FakeRegisteredCase> _cases = [];

  /// The first number of a registered case; the seed stops below it.
  static const firstNumber = 600;

  List<FakeRegisteredCase> get all => List.unmodifiable(_cases);

  /// The number the next registered case gets, as `C-2026-0600`.
  String nextNumber() =>
      'C-2026-${(firstNumber + _cases.length).toString().padLeft(4, '0')}';

  void add(FakeRegisteredCase registered) => _cases.add(registered);

  FakeRegisteredCase? of(String caseId) {
    for (final registered in _cases) {
      if (registered.item.caseId == caseId) return registered;
    }
    return null;
  }
}
