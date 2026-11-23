import 'package:admin_users/gen/l10n/admin_users_localizations.dart';
import 'package:admin_users/src/features/users/presentation/widgets/users_pagination.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows the 1-based page and reports 1-based pages', (
    tester,
  ) async {
    final pages = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          AdminUsersLocalizations.delegate,
          DesignSystemLocalizations.delegate,
        ],
        supportedLocales: AdminUsersLocalizations.supportedLocales,
        home: Scaffold(
          body: UsersPagination(
            pagination: const PaginationMeta(
              page: 2,
              limit: 20,
              totalItems: 60,
              totalPages: 3,
              hasNext: true,
              hasPrevious: true,
            ),
            onPageChanged: pages.add,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Page 2 of 3'), findsOneWidget);
    expect(
      tester
          .widget<KezinDesktopPagination>(
            find.byType(KezinDesktopPagination),
          )
          .currentIndex,
      1,
    );
    await tester.tap(find.bySemanticsLabel('Next page'));
    await tester.tap(find.text('1'));
    expect(pages, [3, 1]);
  });

  testWidgets('no pages and a stale page show a page that exists', (
    tester,
  ) async {
    Future<List<int>> pumpMeta(int page, int totalPages) async {
      final pages = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: KezinTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            AdminUsersLocalizations.delegate,
            DesignSystemLocalizations.delegate,
          ],
          supportedLocales: AdminUsersLocalizations.supportedLocales,
          home: Scaffold(
            body: UsersPagination(
              pagination: PaginationMeta(
                page: page,
                limit: 20,
                totalItems: 0,
                totalPages: totalPages,
                hasNext: false,
                hasPrevious: page > 1,
              ),
              onPageChanged: pages.add,
            ),
          ),
        ),
      );
      return pages;
    }

    await pumpMeta(1, 0);
    expect(tester.takeException(), isNull);
    expect(find.text('Page 1 of 1'), findsOneWidget);

    final pages = await pumpMeta(5, 3);
    expect(tester.takeException(), isNull);
    expect(find.text('Page 3 of 3'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Previous page'));
    expect(pages, [2]);
  });
}
