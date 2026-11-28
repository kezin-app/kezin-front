import 'package:client_app/src/common/presentation/navigation/account_deletion_request.dart';
import 'package:client_app/src/common/presentation/navigation/account_state_coordinator.dart';
import 'package:client_app/src/common/presentation/navigation/registration_request.dart';
import 'package:client_app/src/common/presentation/navigation/sign_in_request.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockUserBloc extends Mock implements UserBloc {}

class _MockHolder extends Mock implements AccountRestrictionHolder {}

void main() {
  late _MockUserBloc userBloc;
  late _MockHolder holder;
  late AccountDeletionRequest deletion;
  late SignInRequest signIn;
  late RegistrationRequest registration;
  late AccountStateCoordinator coordinator;
  late UserState userState;

  User userWith({
    UserStatus status = UserStatus.active,
    AccountRestriction? restriction,
  }) => User(
    id: 'user-1',
    email: '',
    role: UserRole.user,
    status: status,
    isVerified: true,
    createdAt: DateTime.utc(2026),
    isUserDataUploaded: true,
    restriction: restriction,
  );

  setUpAll(() {
    registerFallbackValue(const UserEvent.refreshUser());
    registerFallbackValue(const AccountRestriction(status: UserStatus.banned));
  });

  setUp(() {
    userBloc = _MockUserBloc();
    holder = _MockHolder();
    deletion = AccountDeletionRequest();
    signIn = SignInRequest()..request();
    registration = RegistrationRequest()..request();
    userState = UserState(
      user: userWith(),
      status: const StateStatus.success(),
    );
    when(() => userBloc.state).thenAnswer((_) => userState);
    coordinator = AccountStateCoordinator(
      userBloc: userBloc,
      restrictionHolder: holder,
      deletionRequest: deletion,
      signInRequest: signIn,
      registrationRequest: registration,
    );
  });

  tearDown(() {
    deletion.dispose();
    signIn.dispose();
    registration.dispose();
  });

  final suspended = AccountRestriction(
    status: UserStatus.suspended,
    reason: 'Spam',
    blockedUntil: DateTime.utc(2026, 12, 12),
    appealCaseId: 'case-1',
  );

  AccountRestrictionReport report({required bool blockedOperation}) =>
      AccountRestrictionReport(
        banned: false,
        blockedUntil: DateTime.utc(2026, 12, 12),
        statusReason: 'Spam',
        appealCaseId: 'case-1',
        blockedOperation: blockedOperation,
      );

  test('a refused operation keeps the details and refreshes the user (D3)', () {
    coordinator.handle(report(blockedOperation: true));

    verify(() => holder.hold(suspended)).called(1);
    verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);
  });

  test('a restricted refresh refreshes a shown user', () {
    coordinator.handle(report(blockedOperation: false));

    verify(() => holder.hold(suspended)).called(1);
    verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);
  });

  test('a restricted refresh during a load leaves the load alone', () {
    userState = UserState(
      user: userWith(),
      status: const StateStatus.loading(),
    );

    coordinator.handle(report(blockedOperation: false));

    verify(() => holder.hold(suspended)).called(1);
    verifyNever(() => userBloc.add(any()));
  });

  test('a user that already shows the restriction is not refreshed', () {
    userState = UserState(
      user: userWith(status: UserStatus.suspended, restriction: suspended),
      status: const StateStatus.success(),
    );

    coordinator.handle(report(blockedOperation: true));

    verifyNever(() => userBloc.add(any()));
  });

  test('a ban is reported as a ban', () {
    coordinator.handle(
      const AccountRestrictionReport(banned: true, blockedOperation: true),
    );

    verify(
      () => holder.hold(const AccountRestriction(status: UserStatus.banned)),
    ).called(1);
  });

  test('a pending deletion opens the deletion state over the guest', () {
    coordinator.handle(
      AccountDeletionPendingReport(dueOn: DateTime(2026, 12, 27)),
    );

    expect(
      deletion.notice.value,
      AccountDeletionNotice(dueOn: DateTime(2026, 12, 27)),
    );
    expect(signIn.requested.value, isFalse);
    expect(registration.requested.value, isFalse);
    verify(() => userBloc.add(const UserEvent.refreshUser())).called(1);
  });
}
