import 'package:admin_analytics/admin_analytics.dart';
import 'package:admin_analytics/src/common/domain/entities/analytics_csv.dart';
import 'package:admin_analytics/src/common/domain/services/csv_file_saver.dart';
import 'package:admin_test_support/admin_test_support.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

/// The roles that read the metrics and the funnel (BRQ-13 4.2: Admin and
/// Moderator view metrics, Support has no access; decision 206-1: Support
/// is `403` without a request, super admin counts as Admin).
const analyticsReaders = {
  AdminStaffRole.superAdmin,
  AdminStaffRole.admin,
  AdminStaffRole.moderator,
};

/// The roles that export and read the users from Kazakhstan (BRQ-13 4.2:
/// the bulk export is Admin's; S4 is the regulator report; decision 206-3).
const analyticsAdmins = {AdminStaffRole.superAdmin, AdminStaffRole.admin};

/// The languages the role and status matrices run in.
const matrixLocales = [Locale('en'), Locale('ru')];

const metricsPath = '/home/metrics';
const funnelPath = '/home/metrics/funnel';
const userCountsPath = '/home/metrics/users';

AdminAnalyticsLocalizations analyticsL10n(Locale locale) =>
    lookupAdminAnalyticsLocalizations(locale);

/// Starts the fake environment signed in as [role], lets [prepare] hold or
/// fail a call or swap a service, pumps the real screen at [path] in
/// [locale] and, with [settle], lets the first load finish.
Future<AdminFakeEnvironment> openAnalytics(
  WidgetTester tester, {
  required AdminStaffRole role,
  required String path,
  Locale locale = const Locale('en'),
  bool settle = true,
  Future<void> Function(AdminFakeEnvironment env)? prepare,
}) async {
  final env = await AdminFakeEnvironment.create(role: role);
  addTearDown(env.dispose);
  if (prepare != null) await prepare(env);
  await pumpAnalyticsRoutes(tester, path: path, locale: locale);
  if (settle) await settleAdmin(tester);
  return env;
}

/// A `Text` whose string is [build] with any value in place of its
/// argument (for a text written by a localization with a parameter).
Finder findTextLike(String Function(String value) build) {
  const marker = '\u0001';
  final parts = build(marker).split(marker).map(RegExp.escape);
  final pattern = RegExp('^${parts.join('.+?')}\$');
  return find.byWidgetPredicate(
    (widget) => widget is Text && pattern.hasMatch(widget.data ?? ''),
  );
}

/// The table (or block) of the screen announced by [label] to assistive
/// technology.
Finder semanticsContainer(String label) => find
    .byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.container &&
          widget.properties.label == label,
    )
    .first;

/// Every string shown inside [within], in tree order.
List<String> textsWithin(WidgetTester tester, Finder within) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(of: within, matching: find.byType(Text)),
  ))
    ?text.data,
];

/// The [cells] texts of a table row, starting at its [first] cell.
List<String> rowStartingWith(
  WidgetTester tester,
  Finder table,
  String first,
  int cells,
) {
  final texts = textsWithin(tester, table);
  final start = texts.indexOf(first);
  expect(start, isNonNegative, reason: 'a row starting with $first');
  return texts.sublist(start, start + cells);
}

/// Every string shown anywhere on the screen.
List<String> allTexts(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(find.byType(Text))) ?text.data,
];

/// The bloc of the pumped screen, read from the view [view].
B blocOf<B extends Object>(WidgetTester tester, Type view) =>
    tester.element(find.byType(view)).read<B>();

class MockCsvFileSaver extends Mock implements CsvFileSaver {}

/// Replaces the browser download with a double that keeps the files it is
/// handed (a browser download cannot run in a widget test).
Future<MockCsvFileSaver> useCapturingCsvSaver() async {
  registerFallbackValue(const AnalyticsCsv(fileName: '', content: ''));
  final saver = MockCsvFileSaver();
  when(() => saver.save(any())).thenAnswer((_) async => const Right(unit));
  if (sl.isRegistered<CsvFileSaver>()) await sl.unregister<CsvFileSaver>();
  sl.registerSingleton<CsvFileSaver>(saver);
  return saver;
}

/// Like `pumpAdminRoutes`, with the `Scaffold` the shell puts around the
/// content, so that a snackbar has somewhere to show. (Needs coordinator:
/// `pumpAdminRoutes` could take a `scaffold` flag instead.)
Future<AdminTestRouter> pumpAnalyticsRoutes(
  WidgetTester tester, {
  required String path,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = adminContentSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = AdminTestRouter(adminAnalyticsRoutes);
  addTearDown(router.dispose);
  final badges = AdminSectionBadges();
  addTearDown(badges.dispose);
  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(
          value: AdminPathOpener((opened) {
            router.openedPaths.add(opened);
            return router.navigatePath(opened);
          }),
        ),
        RepositoryProvider.value(value: badges),
      ],
      child: MaterialApp.router(
        theme: KezinTheme.light(),
        locale: locale,
        localizationsDelegates: adminTestLocalizationsDelegates,
        supportedLocales: adminTestLocales,
        builder: (context, child) => Scaffold(body: child),
        routerConfig: router.config(
          includePrefixMatches: true,
          deepLinkBuilder: (_) => DeepLink.path(path),
        ),
      ),
    ),
  );
  await tester.pump();
  return router;
}
