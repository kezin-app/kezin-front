import 'package:admin_users/src/features/user_profile/domain/entities/commercial_badge.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/commercial_badge_params.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_privacy_level.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_request.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_tab.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/get_user_profile_use_case.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/load_user_tab_use_case.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/set_commercial_badge_use_case.dart';
import 'package:admin_users/src/features/user_profile/presentation/blocs/commercial_badge_bloc.dart';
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

class _MockSet extends Mock implements SetCommercialBadgeUseCase {}

void main() {
  late _MockGetProfile getProfile;
  late _MockSet setBadge;

  setUpAll(() {
    registerFallbackValue(const UserProfileRequest(userId: 'u'));
    registerFallbackValue(
      const CommercialBadgeParams(userId: 'u', isCommercial: true, reason: 'r'),
    );
    registerFallbackValue(
      const LoadUserTabParams(userId: 'u', tab: UserProfileTab.blocksBy),
    );
  });

  setUp(() {
    getProfile = _MockGetProfile();
    setBadge = _MockSet();
    final loadTab = _MockLoadTab();
    when(() => loadTab(any())).thenAnswer((_) async => Right(tabPage([])));
    sl
      ..registerFactory<UserTabBloc>(() => UserTabBloc(loadTab))
      ..registerFactory<CommercialBadgeBloc>(
        () => CommercialBadgeBloc(setBadge),
      );
  });

  tearDown(sl.reset);

  void answer({
    required bool canSet,
    bool isCommercial = false,
    UserCommercialSetBy? by,
  }) => when(() => getProfile(any())).thenAnswer(
    (_) async => Right(
      OpenedUserProfile(
        profile: profileOf(
          UserPrivacyLevel.basic,
          isCommercial: isCommercial,
          commercialSetBy: by,
        ),
        canApplyAction: false,
        canSetCommercial: canSet,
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

  testWidgets('a moderator sets the badge with a reason and sees it set', (
    tester,
  ) async {
    answer(canSet: true);
    when(() => setBadge(any())).thenAnswer(
      (_) async => const Right(CommercialBadge(isCommercial: true)),
    );
    await pump(tester);
    expect(find.text('The badge is not set.'), findsOneWidget);
    expect(
      find.textContaining('cannot turn off a badge set by a moderator'),
      findsOneWidget,
    );

    answer(
      canSet: true,
      isCommercial: true,
      by: UserCommercialSetBy.moderator,
    );
    await tester.tap(find.text('Set badge'));
    await settle(tester);
    await tester.enterText(
      find.byType(EditableText).first,
      'Charges for tickets',
    );
    await tester.tap(find.text('Set badge').last);
    await settle(tester);
    final sent =
        verify(() => setBadge(captureAny())).captured.single
            as CommercialBadgeParams;
    expect(sent.isCommercial, isTrue);
    expect(sent.reason, 'Charges for tickets');
    expect(find.text('The badge was set'), findsOneWidget);
    expect(find.text('The badge is set by a moderator.'), findsOneWidget);
  });

  testWidgets('a moderator clears a badge with a reason', (tester) async {
    answer(canSet: true, isCommercial: true, by: UserCommercialSetBy.moderator);
    when(() => setBadge(any())).thenAnswer(
      (_) async => const Right(CommercialBadge(isCommercial: false)),
    );
    await pump(tester);
    answer(canSet: true);
    await tester.tap(find.text('Clear badge'));
    await settle(tester);
    await tester.enterText(
      find.byType(EditableText).first,
      'Badge was a mistake',
    );
    await tester.tap(find.text('Clear badge').last);
    await settle(tester);
    final sent =
        verify(() => setBadge(captureAny())).captured.single
            as CommercialBadgeParams;
    expect(sent.isCommercial, isFalse);
    expect(find.text('The badge was cleared'), findsOneWidget);
    expect(find.text('The badge is not set.'), findsOneWidget);
  });

  testWidgets('a short reason is refused in the form', (tester) async {
    answer(canSet: true);
    await pump(tester);
    await tester.tap(find.text('Set badge'));
    await settle(tester);
    await tester.enterText(find.byType(EditableText).first, 'no');
    await tester.tap(find.text('Set badge').last);
    await settle(tester);
    verifyNever(() => setBadge(any()));
    expect(find.textContaining('Enter a reason of 5 to 1000'), findsOneWidget);
  });

  testWidgets('support does not see the control', (tester) async {
    answer(canSet: false, isCommercial: true, by: UserCommercialSetBy.user);
    await pump(tester);
    expect(find.text('The badge is set by the user.'), findsOneWidget);
    expect(find.text('Set badge'), findsNothing);
    expect(find.text('Clear badge'), findsNothing);
  });
}
