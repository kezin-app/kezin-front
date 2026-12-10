import 'dart:async';

import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:dio/dio.dart';

/// Lets a widget test hold, count and fail the calls of the seeded fakes.
///
/// A fake data source names each of its operations (`<feature>.<method>`,
/// for example `staff_accounts.create`) and calls [enter] first thing in the
/// method. A test then holds the answer to look at the screen while the
/// request is in flight, counts the requests a double tap sent, or makes
/// the next call fail:
///
/// ```dart
/// final calls = FakeCallControl.instance;
/// calls.hold(FakeStaffAccountRemoteDataSource.createOp);
/// await tester.tap(submit);
/// await tester.pump();
/// // ... the button shows its loading state ...
/// calls.release(FakeStaffAccountRemoteDataSource.createOp);
/// ```
///
/// One instance per test: `AdminFakeEnvironment.create` resets it.
class FakeCallControl {
  FakeCallControl._();

  static FakeCallControl instance = FakeCallControl._();

  /// Forgets every count, hold and queued failure.
  static void reset() {
    for (final hold in instance._holds.values) {
      if (!hold.isCompleted) hold.complete();
    }
    instance = FakeCallControl._();
  }

  final Map<String, int> _calls = {};
  final Map<String, Completer<void>> _holds = {};
  final Map<String, List<DioException>> _failures = {};

  /// Called by a fake at the start of [operation]: counts the call, waits
  /// while the operation is held, then throws the next queued failure.
  Future<void> enter(String operation) async {
    _calls[operation] = calls(operation) + 1;
    final hold = _holds[operation];
    if (hold != null) await hold.future;
    final queued = _failures[operation];
    if (queued != null && queued.isNotEmpty) throw queued.removeAt(0);
  }

  /// How many times [operation] was requested.
  int calls(String operation) => _calls[operation] ?? 0;

  /// Keeps every call of [operation] waiting until [release].
  void hold(String operation) =>
      _holds.putIfAbsent(operation, Completer<void>.new);

  /// Lets the held calls of [operation] answer.
  void release(String operation) {
    final hold = _holds.remove(operation);
    if (hold != null && !hold.isCompleted) hold.complete();
  }

  /// Makes the next call of [operation] fail like the generated client does
  /// for an error status.
  void failNext(
    String operation, {
    int statusCode = 500,
    String errorCode = 'INTERNAL_ERROR',
  }) => _failures
      .putIfAbsent(operation, () => [])
      .add(
        fakeAdminApiError(
          path: '/fake/$operation',
          statusCode: statusCode,
          errorCode: errorCode,
        ),
      );
}
