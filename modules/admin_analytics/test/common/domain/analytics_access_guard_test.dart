import 'package:admin_analytics/src/common/domain/entities/analytics_period.dart';
import 'package:admin_analytics/src/common/domain/services/analytics_access_guard.dart';
import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../helpers/analytics_fixtures.dart';

class _MockSession extends Mock implements AdminStaffSessionContract {}

String? _code(Either<Failure, Object?> result) => result.fold(
  (failure) => failure is AdminApiFailure ? failure.errorCode : 'other',
  (_) => null,
);

void main() {
  late _MockSession session;
  late AnalyticsAccessGuard guard;

  setUp(() {
    session = _MockSession();
    guard = AnalyticsAccessGuard(session);
  });

  void signIn(AdminStaffRole? role) => when(
    () => session.currentStaff,
  ).thenReturn(role == null ? null : staffOf(role));

  test('nobody signed in is unauthorized', () {
    signIn(null);

    expect(guard.check('test').swap().toOption().isSome(), isTrue);
    expect(_code(guard.check('test')), 'other');
  });

  test('Support has no metrics section', () {
    signIn(AdminStaffRole.support);

    expect(_code(guard.check('test')), 'FORBIDDEN');
  });

  test('a moderator reads but neither exports nor sees the user counts', () {
    signIn(AdminStaffRole.moderator);

    expect(guard.check('test').isRight(), isTrue);
    expect(_code(guard.check('test', export: true)), 'FORBIDDEN');
    expect(_code(guard.check('test', userCounts: true)), 'FORBIDDEN');
  });

  for (final role in [AdminStaffRole.admin, AdminStaffRole.superAdmin]) {
    test('${role.name} exports and sees the user counts', () {
      signIn(role);

      final access = guard
          .check('test', export: true, userCounts: true)
          .getOrElse(() => throw StateError('refused'));
      expect(access.canExport, isTrue);
      expect(access.canViewUserCounts, isTrue);
    });
  }

  test('a period that starts after it ends is ANALYTICS_RANGE_INVALID', () {
    final bad = AnalyticsPeriod(
      from: DateTime(2026, 11, 20),
      to: DateTime(2026, 10, 15),
    );
    final good = AnalyticsPeriod.lastDays(DateTime(2026, 11, 27), 7);

    expect(
      (guard.checkPeriod('test', bad) as AdminApiFailure?)?.errorCode,
      'ANALYTICS_RANGE_INVALID',
    );
    expect(guard.checkPeriod('test', good), isNull);
    expect(good.fromParam, '2026-11-21');
    expect(good.toParam, '2026-11-27');
  });
}
