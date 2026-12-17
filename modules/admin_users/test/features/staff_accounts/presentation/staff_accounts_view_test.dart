import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/src/common/presentation/blocs/user_list_bloc.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/create_staff_account_params.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account_action_params.dart';
import 'package:admin_users/src/features/staff_accounts/domain/failures/staff_account_input_failure.dart';
import 'package:admin_users/src/features/staff_accounts/domain/usecases/apply_staff_account_action_use_case.dart';
import 'package:admin_users/src/features/staff_accounts/domain/usecases/create_staff_account_use_case.dart';
import 'package:admin_users/src/features/staff_accounts/domain/usecases/list_staff_accounts_use_case.dart';
import 'package:admin_users/src/features/staff_accounts/presentation/blocs/staff_account_action_bloc.dart';
import 'package:admin_users/src/features/staff_accounts/presentation/blocs/staff_account_create_bloc.dart';
import 'package:admin_users/src/features/staff_accounts/presentation/blocs/staff_accounts_bloc.dart';
import 'package:admin_users/src/features/staff_accounts/presentation/widgets/staff_accounts_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/pump_users.dart';
import '../../../helpers/section_access.dart';
import '../../../helpers/staff_fixtures.dart';

class _MockList extends Mock implements ListStaffAccountsUseCase {}

class _MockCreate extends Mock implements CreateStaffAccountUseCase {}

class _MockAction extends Mock implements ApplyStaffAccountActionUseCase {}

Failure _failure(int status, String code) => AdminApiFailure(
  source: 'test',
  statusCode: status,
  errorCode: code,
  details: FailureDetails(statusCode: status),
);

void main() {
  late _MockList list;
  late _MockCreate create;
  late _MockAction action;

  setUpAll(() {
    registerFallbackValue(
      const CreateStaffAccountParams(
        email: 'a@b.c',
        displayName: 'Ab',
        role: AdminStaffRole.admin,
      ),
    );
    registerFallbackValue(
      const StaffAccountActionParams(
        kind: StaffAccountActionKind.disable,
        userId: 'u',
        reason: 'r',
      ),
    );
  });

  setUp(() {
    list = _MockList();
    create = _MockCreate();
    action = _MockAction();
    sl
      ..registerFactory<StaffAccountCreateBloc>(
        () => StaffAccountCreateBloc(create),
      )
      ..registerFactory<StaffAccountActionBloc>(
        () => StaffAccountActionBloc(action),
      );
    when(() => list(any())).thenAnswer(
      (_) async => Right(
        openedStaff([
          staffOf('self', role: AdminStaffRole.superAdmin),
          staffOf(
            'emergency',
            role: AdminStaffRole.superAdmin,
            emergency: true,
          ),
          staffOf('mod'),
          staffOf('old', state: StaffAccountState.disabled),
        ]),
      ),
    );
  });

  tearDown(sl.reset);

  Future<void> pump(WidgetTester tester) async {
    final bloc = StaffAccountsBloc(list)..add(const UserListStartedEvent());
    addTearDown(bloc.close);
    await pumpUsers(
      tester,
      BlocProvider.value(
        value: bloc,
        child: const SectionAccessScope(child: StaffAccountsView()),
      ),
    );
  }

  /// Opens the row menu of [name] and chooses [action].
  Future<void> choose(WidgetTester tester, String action, String name) async {
    await tester.tap(find.bySemanticsLabel('Actions: $name'));
    await settle(tester);
    await tester.tap(find.text(action).last);
    await settle(tester);
  }

  Future<void> reasonAndSubmit(
    WidgetTester tester,
    String submit, {
    String reason = 'Left the team',
  }) async {
    await tester.enterText(find.byType(EditableText).last, reason);
    await tester.tap(find.text(submit).last);
    await settle(tester);
  }

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('lists staff with role, state, emergency marker and no MFA', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Member emergency'), findsOneWidget);
    expect(find.text('Emergency'), findsOneWidget);
    expect(find.text('Disabled'), findsOneWidget);
    expect(find.text('Super admin'), findsNWidgets(2));
    expect(find.textContaining('MFA'), findsNothing);
    expect(find.textContaining('Reset'), findsNothing);
  });

  testWidgets("one's own row offers no role change or disable", (
    tester,
  ) async {
    await pump(tester);
    List<String> actionsOf(String name) => [
      for (final item
          in tester
              .widget<KezinTableRowMenu>(
                find.byWidgetPredicate(
                  (widget) =>
                      widget is KezinTableRowMenu &&
                      widget.semanticLabel == 'Actions: $name',
                ),
              )
              .items)
        item.label,
    ];
    const link = 'Issue a new setup link';
    const signOut = 'Sign out everywhere';
    expect(actionsOf('Member self'), [link, signOut]);
    expect(actionsOf('Member mod'), [
      'Change the role',
      link,
      signOut,
      'Disable',
    ]);
    expect(actionsOf('Member old'), [
      'Change the role',
      link,
      signOut,
      'Enable',
    ]);
  });

  testWidgets('create shows the one-time link once, with copy', (tester) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    when(() => create(any())).thenAnswer(
      (_) async => Right(
        StaffAccountCreated(account: staffOf('new'), setupLink: setupLink),
      ),
    );
    await pump(tester);
    await tester.tap(find.text('Create account'));
    await settle(tester);
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), 'new@example.test');
    await tester.enterText(fields.at(1), 'New Member');
    await tester.tap(find.text('Create account').last);
    await settle(tester);

    final sent =
        verify(() => create(captureAny())).captured.single
            as CreateStaffAccountParams;
    expect(sent.email, 'new@example.test');
    expect(sent.role, AdminStaffRole.moderator);
    expect(sent.isEmergency, isFalse);
    expect(
      find.text('https://admin.example.test/setup?token=abc123'),
      findsOneWidget,
    );
    expect(find.text('Shown once'), findsOneWidget);
    // The link is readable by assistive technology, not only copyable.
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.value ==
                'https://admin.example.test/setup?token=abc123',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Copy link'));
    await settle(tester);
    expect(copied, ['https://admin.example.test/setup?token=abc123']);

    await tester.tap(find.text('Done'));
    await settle(tester);
    expect(
      find.text('https://admin.example.test/setup?token=abc123'),
      findsNothing,
    );
  });

  testWidgets('refused fields are marked and a long name is kept', (
    tester,
  ) async {
    when(() => create(any())).thenAnswer(
      (_) async => const Left(
        StaffAccountInputFailure(
          source: 'test',
          invalidEmail: true,
          invalidName: true,
        ),
      ),
    );
    await pump(tester);
    await tester.tap(find.text('Create account'));
    await settle(tester);
    await tester.enterText(find.byType(EditableText).at(1), 'x' * 300);
    await tester.tap(find.text('Create account').last);
    await settle(tester);

    expect(
      find.text('Enter an email address, for example name@example.com'),
      findsOneWidget,
    );
    expect(find.text('Enter 2 to 40 characters'), findsOneWidget);
    // The name is not cut at 40 characters without notice.
    final sent =
        verify(() => create(captureAny())).captured.single
            as CreateStaffAccountParams;
    expect(sent.displayName, 'x' * 300);
  });

  testWidgets('an e-mail already taken shows its message in the dialog', (
    tester,
  ) async {
    when(() => create(any())).thenAnswer(
      (_) async => Left(_failure(409, 'ADMIN_STAFF_EMAIL_TAKEN')),
    );
    await pump(tester);
    await tester.tap(find.text('Create account'));
    await settle(tester);
    await tester.enterText(find.byType(EditableText).at(0), 'mod@example.test');
    await tester.enterText(find.byType(EditableText).at(1), 'Someone');
    await tester.tap(find.text('Create account').last);
    await settle(tester);
    expect(
      find.text('An account with this e-mail already exists.'),
      findsOneWidget,
    );
    expect(find.text('Create a staff account'), findsOneWidget);
  });

  testWidgets('the emergency checkbox is only for the super admin role', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Create account'));
    await settle(tester);
    expect(find.text('Emergency admin account'), findsOneWidget);
    // With the default moderator role the checkbox is off and disabled.
    await tester.tap(find.text('Emergency admin account'));
    await settle(tester);
    when(() => create(any())).thenAnswer(
      (_) async => Right(
        StaffAccountCreated(account: staffOf('new'), setupLink: setupLink),
      ),
    );
    await tester.enterText(find.byType(EditableText).at(0), 'e@example.test');
    await tester.enterText(find.byType(EditableText).at(1), 'Emergency');
    await tester.tap(find.text('Create account').last);
    await settle(tester);
    final sent =
        verify(() => create(captureAny())).captured.single
            as CreateStaffAccountParams;
    expect(sent.isEmergency, isFalse);
  });

  testWidgets('disable asks for a reason and sends the member', (tester) async {
    when(() => action(any())).thenAnswer(
      (_) async => Right(StaffActionOutcome(account: staffOf('mod'))),
    );
    await pump(tester);
    await choose(tester, 'Disable', 'Member mod');
    expect(find.textContaining('every session is ended'), findsOneWidget);
    await reasonAndSubmit(tester, 'Disable');
    final sent =
        verify(() => action(captureAny())).captured.single
            as StaffAccountActionParams;
    expect(sent.kind, StaffAccountActionKind.disable);
    expect(sent.userId, 'mod');
    expect(sent.reason, 'Left the team');
    expect(find.text('The account was disabled'), findsOneWidget);
  });

  testWidgets('enable, sign out everywhere and role change send their kind', (
    tester,
  ) async {
    when(() => action(any())).thenAnswer(
      (_) async => const Right(StaffActionOutcome(revokedSessions: 2)),
    );
    await pump(tester);

    await choose(tester, 'Enable', 'Member old');
    await reasonAndSubmit(tester, 'Enable', reason: 'Returned to work');
    await choose(tester, 'Sign out everywhere', 'Member mod');
    await reasonAndSubmit(tester, 'Sign out', reason: 'Lost laptop');
    await choose(tester, 'Change the role', 'Member mod');
    await reasonAndSubmit(tester, 'Change role', reason: 'Promoted');

    final kinds = verify(
      () => action(captureAny()),
    ).captured.cast<StaffAccountActionParams>();
    expect(kinds.map((p) => p.kind), [
      StaffAccountActionKind.enable,
      StaffAccountActionKind.revokeSessions,
      StaffAccountActionKind.changeRole,
    ]);
    expect(kinds.last.role, AdminStaffRole.moderator);
  });

  testWidgets('a new setup link is shown once after a reason', (tester) async {
    when(() => action(any())).thenAnswer(
      (_) async => Right(StaffActionOutcome(setupLink: setupLink)),
    );
    await pump(tester);
    await choose(tester, 'Issue a new setup link', 'Member mod');
    await reasonAndSubmit(tester, 'Issue link', reason: 'Forgot password');
    expect(
      find.text('https://admin.example.test/setup?token=abc123'),
      findsOneWidget,
    );
    await tester.tap(find.text('Done'));
    await settle(tester);
    expect(
      find.text('https://admin.example.test/setup?token=abc123'),
      findsNothing,
    );
  });

  testWidgets('the last super admin message shows in the dialog', (
    tester,
  ) async {
    when(() => action(any())).thenAnswer(
      (_) async => Left(_failure(409, 'ADMIN_STAFF_LAST_SUPER_ADMIN')),
    );
    await pump(tester);
    await choose(tester, 'Change the role', 'Member emergency');
    await reasonAndSubmit(tester, 'Change role', reason: 'Reorganisation');
    expect(find.textContaining('last active super admin'), findsOneWidget);
  });

  testWidgets('a non-super-admin sees the not-available state', (
    tester,
  ) async {
    when(() => list(any())).thenAnswer(
      (_) async => Left(_failure(403, 'FORBIDDEN')),
    );
    await pump(tester);
    expect(find.text('Create account'), findsNothing);
  });
}
