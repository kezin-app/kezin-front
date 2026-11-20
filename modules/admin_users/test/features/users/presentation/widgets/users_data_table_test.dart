import 'package:admin_users/gen/l10n/admin_users_localizations.dart';
import 'package:admin_users/src/features/users/domain/entities/users_query.dart';
import 'package:admin_users/src/features/users/presentation/widgets/users_data_table.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

User _user(int i) => User(
  id: 'id$i',
  email: 'user$i@kezin.kz',
  role: UserRole.user,
  status: UserStatus.active,
  isVerified: i.isEven,
  createdAt: DateTime.utc(2026, 10, 30),
  isUserDataUploaded: true,
);

void main() {
  late List<UsersSortField> sorts;
  late List<User> taps;
  late int retries;

  setUp(() {
    sorts = [];
    taps = [];
    retries = 0;
  });

  Future<void> pump(
    WidgetTester tester, {
    List<User> users = const [],
    bool loading = false,
    Failure? failure,
  }) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          AdminUsersLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: AdminUsersLocalizations.supportedLocales,
        home: Scaffold(
          body: UsersDataTable(
            users: users,
            query: const UsersQuery(),
            loading: loading,
            failure: failure,
            onRetry: () => retries++,
            onSortChanged: sorts.add,
            onUserTap: taps.add,
          ),
        ),
      ),
    );
  }

  testWidgets('error state: retry calls back', (tester) async {
    await pump(
      tester,
      failure: const BackendFailure(source: 'test', message: 'Server down'),
    );
    expect(find.text('Could not load users'), findsOneWidget);
    expect(find.text('Server down'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
  });

  testWidgets('loading without users: skeleton rows', (tester) async {
    await pump(tester, loading: true);
    expect(tester.takeException(), isNull);
    expect(find.text('No users found'), findsNothing);
    expect(find.bySemanticsLabel('Loading table'), findsOneWidget);
  });

  testWidgets('loading with users: rows stay', (tester) async {
    await pump(tester, users: [_user(1)], loading: true);
    expect(find.text('user1@kezin.kz'), findsOneWidget);
    expect(find.byType(KezinProgress), findsOneWidget);
  });

  testWidgets('empty state', (tester) async {
    await pump(tester);
    expect(find.text('No users found'), findsOneWidget);
  });

  testWidgets('row tap and sort headers', (tester) async {
    await pump(tester, users: [_user(1), _user(2)]);
    await tester.tap(find.text('user2@kezin.kz'));
    expect(taps.single.id, 'id2');
    for (final label in ['Email', 'Role', 'Status', 'Verified', 'Created at']) {
      await tester.tap(find.text(label));
    }
    // Profile completed is not sortable.
    await tester.tap(find.text('Profile completed'));
    expect(sorts, [
      UsersSortField.email,
      UsersSortField.role,
      UsersSortField.status,
      UsersSortField.isVerified,
      UsersSortField.createdAt,
    ]);
  });
}
