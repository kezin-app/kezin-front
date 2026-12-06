import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/src/features/user_profile/domain/entities/place_legal_hold_params.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/release_legal_hold_params.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_privacy_level.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_request.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_tab.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/get_user_profile_use_case.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/load_user_tab_use_case.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/place_legal_hold_use_case.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/release_legal_hold_use_case.dart';
import 'package:admin_users/src/features/user_profile/presentation/blocs/legal_hold_place_bloc.dart';
import 'package:admin_users/src/features/user_profile/presentation/blocs/legal_hold_release_bloc.dart';
import 'package:admin_users/src/features/user_profile/presentation/blocs/user_profile/user_profile_bloc.dart';
import 'package:admin_users/src/features/user_profile/presentation/blocs/user_tab/user_tab_bloc.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_profile_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/profile_fixtures.dart';
import '../../../helpers/pump_users.dart';

class _MockGetProfile extends Mock implements GetUserProfileUseCase {}

class _MockLoadTab extends Mock implements LoadUserTabUseCase {}

class _MockPlace extends Mock implements PlaceLegalHoldUseCase {}

class _MockRelease extends Mock implements ReleaseLegalHoldUseCase {}

void main() {
  late _MockGetProfile getProfile;
  late _MockPlace place;
  late _MockRelease release;

  setUpAll(() {
    registerFallbackValue(const UserProfileRequest(userId: 'u'));
    registerFallbackValue(const PlaceLegalHoldParams(userId: 'u', reason: 'r'));
    registerFallbackValue(
      const ReleaseLegalHoldParams(userId: 'u', holdId: 'h', reason: 'r'),
    );
    registerFallbackValue(
      const LoadUserTabParams(userId: 'u', tab: UserProfileTab.blocksBy),
    );
  });

  setUp(() {
    getProfile = _MockGetProfile();
    place = _MockPlace();
    release = _MockRelease();
    final loadTab = _MockLoadTab();
    when(() => loadTab(any())).thenAnswer((_) async => Right(tabPage([])));
    sl
      ..registerFactory<UserTabBloc>(() => UserTabBloc(loadTab))
      ..registerFactory<LegalHoldPlaceBloc>(() => LegalHoldPlaceBloc(place))
      ..registerFactory<LegalHoldReleaseBloc>(
        () => LegalHoldReleaseBloc(release),
      );
  });

  tearDown(sl.reset);

  void answer({required bool canManage}) =>
      when(() => getProfile(any())).thenAnswer(
        (_) async => Right(
          OpenedUserProfile(
            profile: profileOf(UserPrivacyLevel.basic),
            canApplyAction: false,
            canManageHolds: canManage,
          ),
        ),
      );

  Future<void> pump(WidgetTester tester) async {
    final bloc = UserProfileBloc(getProfile)
      ..add(const UserProfileStartedEvent(userId: 'user-1', caseId: 'c'));
    addTearDown(bloc.close);
    await pumpUsers(
      tester,
      RepositoryProvider.value(
        value: AdminPathOpener((_) {}),
        child: BlocProvider.value(
          value: bloc,
          child: UserProfileView(onBack: () {}),
        ),
      ),
    );
  }

  final hold = UserLegalHold(
    holdId: 'h1',
    reason: 'Authority request',
    placedAt: DateTime.utc(2026, 11, 30),
    placedBy: 'Admin A.',
  );

  testWidgets('a moderator places a hold with a reason and the list reloads', (
    tester,
  ) async {
    answer(canManage: true);
    when(() => place(any())).thenAnswer((_) async => Right(hold));
    await pump(tester);

    await tester.tap(find.text('Place legal hold'));
    await settle(tester);
    // A reason that is too short is refused in the form, with no request.
    await tester.enterText(find.byType(EditableText).first, 'no');
    await tester.tap(find.text('Place hold'));
    await settle(tester);
    verifyNever(() => place(any()));
    expect(find.textContaining('Enter a reason of 5 to 500'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).first, 'Open complaint');
    await tester.tap(find.text('Place hold'));
    await settle(tester);
    final sent =
        verify(() => place(captureAny())).captured.single
            as PlaceLegalHoldParams;
    expect(sent.reason, 'Open complaint');
    expect(find.text('The legal hold was placed'), findsOneWidget);
    // The profile was read again.
    verify(() => getProfile(any())).called(2);
  });

  testWidgets('releasing a hold asks for a reason and sends the hold id', (
    tester,
  ) async {
    answer(canManage: true);
    when(() => release(any())).thenAnswer((_) async => Right(hold));
    await pump(tester);

    await tester.tap(find.text('Release'));
    await settle(tester);
    await tester.enterText(find.byType(EditableText).first, 'Matter closed');
    await tester.tap(find.text('Release hold'));
    await settle(tester);
    final sent =
        verify(() => release(captureAny())).captured.single
            as ReleaseLegalHoldParams;
    expect(sent.holdId, 'h1');
    expect(sent.reason, 'Matter closed');
    expect(find.text('The legal hold was released'), findsOneWidget);
  });

  testWidgets('a refused request stays in the dialog with its message', (
    tester,
  ) async {
    answer(canManage: true);
    when(() => place(any())).thenAnswer(
      (_) async => const Left(
        AdminApiFailure(
          source: 't',
          statusCode: 404,
          errorCode: 'USER_NOT_FOUND',
          details: FailureDetails(statusCode: 404),
        ),
      ),
    );
    await pump(tester);
    await tester.tap(find.text('Place legal hold'));
    await settle(tester);
    await tester.enterText(find.byType(EditableText).first, 'Open complaint');
    await tester.tap(find.text('Place hold'));
    await settle(tester);
    expect(find.text('This user was not found.'), findsOneWidget);
    expect(find.text('Place a legal hold'), findsOneWidget);
  });

  testWidgets('support sees the holds without any control', (tester) async {
    answer(canManage: false);
    await pump(tester);
    expect(find.textContaining('Authority request'), findsOneWidget);
    expect(find.text('Place legal hold'), findsNothing);
    expect(find.text('Release'), findsNothing);
  });
}
