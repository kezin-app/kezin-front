import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/src/common/presentation/blocs/user_list_bloc.dart';
import 'package:admin_users/src/features/account_deletions/domain/entities/account_deletion.dart';
import 'package:admin_users/src/features/account_deletions/domain/usecases/list_account_deletions_use_case.dart';
import 'package:admin_users/src/features/account_deletions/presentation/blocs/account_deletions_bloc.dart';
import 'package:admin_users/src/features/account_deletions/presentation/widgets/account_deletions_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/pump_users.dart';
import '../../../helpers/section_access.dart';
import '../../../helpers/user_fixtures.dart';

class _MockList extends Mock implements ListAccountDeletionsUseCase {}

AccountDeletion _job(
  String id, {
  AccountDeletionStatus status = AccountDeletionStatus.signInBlocked,
  bool dueSoon = false,
  List<HeldScope> held = const [],
  AccountDeletionSource source = AccountDeletionSource.staff,
}) => AccountDeletion(
  deletionId: id,
  userId: '00000000-0000-4000-8000-0000000000$id',
  source: source,
  reason: AccountDeletionReason.dataSubjectRequest,
  status: status,
  requestedAt: fixtureNow,
  dueOn: '2026-12-15',
  dueSoon: dueSoon,
  heldScopes: held,
);

void main() {
  late _MockList list;

  setUp(() => list = _MockList());

  Future<void> pump(WidgetTester tester) async {
    final bloc = AccountDeletionsBloc(list)..add(const UserListStartedEvent());
    addTearDown(bloc.close);
    await pumpUsers(
      tester,
      BlocProvider.value(
        value: bloc,
        child: const SectionAccessScope(child: AccountDeletionsView()),
      ),
    );
  }

  testWidgets('meets the WCAG 2.2 AA guidelines', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => Right(
        AccountDeletionPage(
          items: [
            _job('11', dueSoon: true),
            _job('12', status: AccountDeletionStatus.partiallyHeld),
          ],
          page: 1,
          totalPages: 1,
          totalItems: 2,
        ),
      ),
    );
    await pump(tester);

    await expectMeetsWcagAa(tester);
  });

  testWidgets('shows status, due date, held scopes and the due-soon marker', (
    tester,
  ) async {
    when(() => list(any())).thenAnswer(
      (_) async => Right(
        AccountDeletionPage(
          items: [
            _job('11', dueSoon: true),
            _job(
              '12',
              status: AccountDeletionStatus.partiallyHeld,
              held: const [
                HeldScope(scope: 'user_data', reason: 'Open complaint'),
              ],
            ),
            _job(
              '13',
              status: AccountDeletionStatus.requested,
              source: AccountDeletionSource.user,
            ),
            _job('14', status: AccountDeletionStatus.completed, dueSoon: true),
          ],
          page: 1,
          totalPages: 1,
          totalItems: 4,
        ),
      ),
    );
    await pump(tester);
    expect(find.text('Sign-in blocked'), findsOneWidget);
    expect(find.text('Partially held'), findsOneWidget);
    expect(find.text('Requested'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('user_data: Open complaint'), findsOneWidget);
    expect(find.text('Dec 15, 2026'), findsNWidgets(4));
    // Only the open job the server flags is marked.
    expect(find.text('Due soon'), findsOneWidget);
    expect(find.text('Staff · Data-subject request'), findsWidgets);
    expect(find.text('User · Data-subject request'), findsOneWidget);
  });

  testWidgets('a moderator sees the not-available state', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => const Left(
        AdminApiFailure(
          source: 't',
          statusCode: 403,
          errorCode: 'FORBIDDEN',
          details: FailureDetails(statusCode: 403),
        ),
      ),
    );
    await pump(tester);
    expect(find.text('Deletions'), findsNothing);
  });

  testWidgets('an empty monitor says so', (tester) async {
    when(() => list(any())).thenAnswer(
      (_) async => const Right(
        AccountDeletionPage(items: [], page: 1, totalPages: 1, totalItems: 0),
      ),
    );
    await pump(tester);
    expect(find.text('No deletions'), findsOneWidget);
  });
}
