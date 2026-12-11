import 'package:admin_analytics/src/common/domain/entities/analytics_access.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../helpers/analytics_fixtures.dart';

void main() {
  const readOnly = AnalyticsAccess.readOnly();
  const full = AnalyticsAccess.full();

  for (final (role, access) in [
    (AdminStaffRole.superAdmin, full),
    (AdminStaffRole.admin, full),
    (AdminStaffRole.moderator, readOnly),
    (AdminStaffRole.support, readOnly),
    (null, readOnly),
  ]) {
    test('the access of ${role?.name ?? 'nobody'}', () {
      expect(accessUseCase(role)(), access);
    });
  }
}
