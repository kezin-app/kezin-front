import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:shared/admin_navigation.dart';

/// What the fake servers of the metrics section share: the Almaty calendar,
/// the range rule of the contract and the role rules of its operations.
/// Every figure the fakes return is an aggregate (BRQ-13 R14).
abstract final class FakeAnalyticsServer {
  /// Asia/Almaty is UTC+5 all year.
  static const almatyOffset = Duration(hours: 5);

  /// The longest period of one request (contract: 400 days after `from`).
  static const maxRangeDays = 400;

  /// The Almaty calendar date of [instant], at midnight (UTC fields).
  static DateTime almatyDate(DateTime instant) {
    final shifted = instant.toUtc().add(almatyOffset);
    return DateTime.utc(shifted.year, shifted.month, shifted.day);
  }

  /// The Monday of the week of [date].
  static DateTime mondayOf(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day - (date.weekday - 1));

  /// Parses a `YYYY-MM-DD` parameter, or null.
  static DateTime? parseDate(String value) {
    final parsed = DateTime.tryParse(value);
    if (parsed == null || value.length != 10) return null;
    return DateTime.utc(parsed.year, parsed.month, parsed.day);
  }

  /// The range the server accepts: both dates valid, `from` not after `to`
  /// and at most [maxRangeDays] days. Throws `ANALYTICS_RANGE_INVALID`.
  static ({DateTime from, DateTime to}) range(
    String path,
    String from,
    String to,
  ) {
    final start = parseDate(from);
    final end = parseDate(to);
    if (start == null ||
        end == null ||
        start.isAfter(end) ||
        end.difference(start).inDays > maxRangeDays) {
      throw fakeAdminApiError(
        path: path,
        statusCode: 422,
        errorCode: 'ANALYTICS_RANGE_INVALID',
      );
    }
    return (from: start, to: end);
  }

  /// Throws `403 FORBIDDEN` unless the signed-in role is one of [roles]; with
  /// no session contract (a test) nobody is refused.
  static void requireRole(
    AdminStaffSessionContract? session,
    String path,
    Set<AdminStaffRole> roles,
  ) {
    final staff = session?.currentStaff;
    if (session != null && (staff == null || !roles.contains(staff.role))) {
      throw fakeAdminApiError(
        path: path,
        statusCode: 403,
        errorCode: 'FORBIDDEN',
      );
    }
  }

  /// The roles that read the metrics and the funnel (Q-ADMIN-SUPPORT-1).
  static const readers = {
    AdminStaffRole.superAdmin,
    AdminStaffRole.admin,
    AdminStaffRole.moderator,
  };

  /// The roles that export and read the regulator counter.
  static const admins = {AdminStaffRole.superAdmin, AdminStaffRole.admin};

  /// A CSV cell: quoted when it holds a comma, a quote or a line break.
  static String csvCell(Object? value) {
    final text = value?.toString() ?? '';
    if (!text.contains(RegExp('[",\n]'))) return text;
    return '"${text.replaceAll('"', '""')}"';
  }
}
