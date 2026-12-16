import 'package:admin_analytics/admin_analytics.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_access.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_category.dart';
import 'package:admin_analytics/src/common/domain/services/analytics_access_guard.dart';
import 'package:admin_analytics/src/common/domain/usecases/get_analytics_access_use_case.dart';
import 'package:admin_analytics/src/features/funnel/domain/entities/funnel.dart';
import 'package:admin_analytics/src/features/metrics/domain/entities/metrics_overview.dart';
import 'package:admin_analytics/src/features/user_counts/domain/entities/kz_user_count_summary.dart';
import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';

final DateTime fixtureNow = DateTime.utc(2026, 11, 27, 10);

const sportCategory = AnalyticsCategory(id: 'cat-sport', name: 'Sport');
const gamesCategory = AnalyticsCategory(id: 'cat-games', name: 'Games');

AdminCurrentStaff staffOf(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'staff-1',
  email: 'staff@example.test',
  displayName: 'Staff',
  role: role,
);

/// The access use case with a staff member of [role] signed in.
GetAnalyticsAccessUseCase accessUseCase([
  AdminStaffRole? role = AdminStaffRole.moderator,
]) => GetAnalyticsAccessUseCase(AnalyticsAccessGuard(_Session(role)));

class _Session extends Fake implements AdminStaffSessionContract {
  _Session(this._role);

  final AdminStaffRole? _role;

  @override
  AdminCurrentStaff? get currentStaff => _role == null ? null : staffOf(_role);
}

AdminApiFailure apiFailure(int status, String code) => AdminApiFailure(
  source: 'test',
  statusCode: status,
  errorCode: code,
  details: FailureDetails(statusCode: status),
);

EventMetric eventMetric({
  String id = 'event-1',
  AnalyticsEventType type = AnalyticsEventType.public,
  AnalyticsCategory category = sportCategory,
  MetricsRecordingStatus status = MetricsRecordingStatus.recorded,
  int records = 7,
  int? confirmations = 10,
  int? attendanceRate = 70,
  int? atStart = 8,
  int capacity = 10,
  int? fillRate = 80,
}) => EventMetric(
  eventId: id,
  type: type,
  category: category,
  startAt: DateTime.utc(2026, 11, 20, 14),
  recordingStatus: status,
  participantRecords: records,
  confirmations: confirmations,
  attendanceRatePercent: attendanceRate,
  participantsAtStart: atStart,
  capacity: capacity,
  fillRatePercent: fillRate,
);

MetricsOverview metricsOverview({
  List<WeeklyMetric>? weeks,
  List<EventMetric>? events,
  AnalyticsAccess access = const AnalyticsAccess.full(),
  int totalPages = 1,
  DateTime? recalculatedAt,
}) {
  final at = recalculatedAt ?? DateTime.utc(2026, 11, 27, 8);
  final eventItems = events ?? [eventMetric()];
  return MetricsOverview(
    weekly: WeeklyMetricsPage(
      items:
          weeks ??
          [WeeklyMetric(weekStart: DateTime(2026, 11, 16), attended: 15)],
      lastRecalculatedAt: at,
    ),
    events: EventMetricsPage(
      items: eventItems,
      lastRecalculatedAt: at,
      page: 1,
      totalPages: totalPages,
      totalItems: eventItems.length,
    ),
    access: access,
  );
}

FunnelSteps steps(int view, int join, int confirm, int attend) =>
    FunnelSteps(view: view, join: join, confirm: confirm, attend: attend);

Counter counter({
  String day = '2026-11-26',
  CounterName name = CounterName.eventView,
  int count = 120,
  AnalyticsPlatform? platform = AnalyticsPlatform.ios,
}) => Counter(
  day: day,
  name: name,
  platform: platform,
  appVersion: '1.2.0',
  screen: 'event_page',
  categoryId: sportCategory.id,
  eventType: AnalyticsEventType.public,
  count: count,
);

KzUserCountSummary kzSummary({bool exceeded = false}) => KzUserCountSummary(
  lastMonth: '2026-10',
  averageDailyLastMonth: exceeded ? 81250 : 62400,
  averageMonthlyLast6Months: 112300,
  monthsIncluded: 6,
  latestDay: '2026-11-26',
  latestCount: 63250,
  alertThreshold: 80000,
  thresholdExceeded: exceeded,
  guestEstimate: const KzGuestEstimate(
    averageDaily: 11200,
    basis: 'distinct devices',
  ),
  methodVersion: 'kz-v1',
);

/// A page of the app under test: the localizations of the module, the design
/// system and `shared`, in English.
Widget analyticsApp(Widget child) => MaterialApp(
  theme: KezinTheme.light(),
  locale: const Locale('en'),
  localizationsDelegates: const [
    ...GlobalMaterialLocalizations.delegates,
    AdminAnalyticsLocalizations.delegate,
    DesignSystemLocalizations.delegate,
    SharedLocalizations.delegate,
  ],
  supportedLocales: AdminAnalyticsLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

/// Pumps frames until the loading states settle.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// A wide window, so the tables show every column.
void useDesktopWindow(WidgetTester tester) {
  tester.view.physicalSize = const Size(2400, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
