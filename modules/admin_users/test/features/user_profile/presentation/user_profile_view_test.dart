import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/src/features/user_profile/domain/entities/user_access_reason.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_privacy_level.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_request.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_tab.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/get_user_profile_use_case.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/load_user_tab_use_case.dart';
import 'package:admin_users/src/features/user_profile/presentation/blocs/user_profile/user_profile_bloc.dart';
import 'package:admin_users/src/features/user_profile/presentation/blocs/user_tab/user_tab_bloc.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_profile_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/profile_fixtures.dart';
import '../../../helpers/pump_users.dart';

class _MockGetProfile extends Mock implements GetUserProfileUseCase {}

class _MockLoadTab extends Mock implements LoadUserTabUseCase {}

Failure _failure(int status, String code) => AdminApiFailure(
  source: 'test',
  statusCode: status,
  errorCode: code,
  details: FailureDetails(statusCode: status),
);

void main() {
  late _MockGetProfile getProfile;
  late _MockLoadTab loadTab;
  late AdminRouteRegistry registry;
  var backs = 0;

  setUpAll(() {
    registerFallbackValue(const UserProfileRequest(userId: 'u'));
    registerFallbackValue(
      const LoadUserTabParams(userId: 'u', tab: UserProfileTab.blocksBy),
    );
  });

  setUp(() {
    getProfile = _MockGetProfile();
    loadTab = _MockLoadTab();
    registry = AdminRouteRegistry();
    backs = 0;
    sl.registerFactory<UserTabBloc>(() => UserTabBloc(loadTab));
    when(() => loadTab(any())).thenAnswer(
      (_) async => Right(tabPage(const ['Person 1'])),
    );
  });

  tearDown(sl.reset);

  void answer(Either<Failure, OpenedUserProfile> result) =>
      when(() => getProfile(any())).thenAnswer((_) async => result);

  Future<UserProfileBloc> pump(
    WidgetTester tester, {
    String? caseId,
  }) async {
    final bloc = UserProfileBloc(getProfile)
      ..add(UserProfileStartedEvent(userId: 'user-1', caseId: caseId));
    addTearDown(bloc.close);
    await pumpUsers(
      tester,
      BlocProvider.value(
        value: bloc,
        child: UserProfileView(onBack: () => backs++),
      ),
      wrap: (app) => RepositoryProvider.value(value: registry, child: app),
    );
    return bloc;
  }

  OpenedUserProfile opened(
    UserPrivacyLevel level, {
    bool canApply = true,
    String? caseId,
  }) => OpenedUserProfile(
    profile: profileOf(level, caseId: caseId),
    canApplyAction: canApply,
  );

  group('accessibility', () {
    testWidgets('the access reason step meets the WCAG 2.2 AA guidelines', (
      tester,
    ) async {
      answer(Right(opened(UserPrivacyLevel.basic)));
      await pump(tester);

      await expectMeetsWcagAa(tester);
    });

    testWidgets('an opened full profile meets them too', (tester) async {
      answer(Right(opened(UserPrivacyLevel.full)));
      await pump(tester, caseId: 'c');

      await expectMeetsWcagAa(tester);
    });
  });

  group('the access reason', () {
    testWidgets('is asked before anything is requested', (tester) async {
      answer(Right(opened(UserPrivacyLevel.basic)));
      await pump(tester);
      expect(find.text('Why do you open this profile?'), findsOneWidget);
      verifyNever(() => getProfile(any()));
      final open = find.text('Open profile');
      expect(open, findsOneWidget);
      await tester.tap(open);
      await settle(tester);
      verifyNever(() => getProfile(any()));
    });

    testWidgets('a chosen reason is sent with the request', (tester) async {
      answer(Right(opened(UserPrivacyLevel.basic)));
      await pump(tester);
      await tester.tap(find.text('Authority request'));
      await settle(tester);
      await tester.tap(find.text('Open profile'));
      await settle(tester);
      final request =
          verify(() => getProfile(captureAny())).captured.single
              as UserProfileRequest;
      expect(request.accessReason, UserAccessReason.authorityRequest);
      expect(request.caseId, isNull);
      expect(find.text('Aigerim S.'), findsOneWidget);
    });

    testWidgets('from a case nobody is asked and the case id is sent', (
      tester,
    ) async {
      answer(Right(opened(UserPrivacyLevel.caseLinked, caseId: 'case-1')));
      await pump(tester, caseId: 'case-1');
      expect(find.text('Why do you open this profile?'), findsNothing);
      final request =
          verify(() => getProfile(captureAny())).captured.single
              as UserProfileRequest;
      expect(request.accessReason, UserAccessReason.caseReview);
      expect(request.caseId, 'case-1');
      expect(find.text('Aigerim S.'), findsOneWidget);
    });
  });

  group('the three privacy levels', () {
    testWidgets('full shows the full phone and the consents', (tester) async {
      answer(Right(opened(UserPrivacyLevel.full)));
      await pump(tester, caseId: 'c');
      expect(find.text('+77010000001'), findsOneWidget);
      expect(find.text('Consents'), findsOneWidget);
      expect(find.text('C1 · Personal data'), findsOneWidget);
      expect(
        find.text('Your role sees the full phone and the consents.'),
        findsOneWidget,
      );
    });

    testWidgets('case-linked shows the masked phone and the consents', (
      tester,
    ) async {
      answer(Right(opened(UserPrivacyLevel.caseLinked, caseId: 'c')));
      await pump(tester, caseId: 'c');
      expect(find.text('•••• 0001'), findsOneWidget);
      expect(find.textContaining('+7701'), findsNothing);
      expect(find.text('Consents'), findsOneWidget);
    });

    testWidgets('consents C1, C2 and C5 show time and document version', (
      tester,
    ) async {
      answer(Right(opened(UserPrivacyLevel.full)));
      await pump(tester, caseId: 'c');
      expect(find.textContaining('version 2.0'), findsOneWidget);
      expect(find.textContaining('version 2.1'), findsOneWidget);
      expect(find.textContaining('Withdrawn'), findsOneWidget);
      expect(find.textContaining('Given'), findsNWidgets(2));
    });

    testWidgets('basic shows the masked phone and no consents', (tester) async {
      answer(Right(opened(UserPrivacyLevel.basic)));
      await pump(tester, caseId: 'c');
      expect(find.text('•••• 0001'), findsOneWidget);
      expect(find.text('Consents'), findsNothing);
      expect(find.text('C1 · Personal data'), findsNothing);
    });
  });

  group('the profile', () {
    testWidgets('shows status, holds, reputation and reliability', (
      tester,
    ) async {
      answer(Right(opened(UserPrivacyLevel.basic)));
      await pump(tester, caseId: 'c');
      expect(find.text('Active'), findsWidgets);
      expect(find.text('SMS, Google'), findsOneWidget);
      expect(find.textContaining('Authority request'), findsOneWidget);
      expect(find.text('Reliability'), findsOneWidget);
      expect(find.text('95 %'), findsOneWidget);
    });

    testWidgets('a 403 is the role state', (tester) async {
      answer(Left(_failure(403, 'FORBIDDEN')));
      await pump(tester, caseId: 'c');
      expect(find.text('Not available for your role'), findsOneWidget);
    });

    testWidgets('a missing user and a case that does not match are states', (
      tester,
    ) async {
      answer(Left(_failure(404, 'USER_NOT_FOUND')));
      await pump(tester, caseId: 'c');
      expect(find.text('User not found'), findsOneWidget);
      await tester.tap(find.text('Back'));
      expect(backs, 1);
    });

    testWidgets('a failure is retried', (tester) async {
      answer(Left(_failure(500, 'INTERNAL')));
      await pump(tester, caseId: 'c');
      expect(find.text('The profile could not be loaded'), findsOneWidget);
      answer(Right(opened(UserPrivacyLevel.basic)));
      await tester.tap(find.text('Try again'));
      await settle(tester);
      expect(find.text('Aigerim S.'), findsOneWidget);
    });
  });

  group('the tabs', () {
    testWidgets('open on blocks by the user and switch direction', (
      tester,
    ) async {
      answer(Right(opened(UserPrivacyLevel.basic)));
      await pump(tester, caseId: 'c');
      verify(
        () => loadTab(
          const LoadUserTabParams(
            userId: 'user-1',
            tab: UserProfileTab.blocksBy,
          ),
        ),
      ).called(1);
      expect(find.text('Person 1'), findsOneWidget);
      await tester.tap(find.text('Against this user'));
      await settle(tester);
      verify(
        () => loadTab(
          const LoadUserTabParams(
            userId: 'user-1',
            tab: UserProfileTab.blocksAgainst,
          ),
        ),
      ).called(1);
    });

    testWidgets('each tab loads its own list', (tester) async {
      answer(Right(opened(UserPrivacyLevel.basic)));
      await pump(tester, caseId: 'c');
      for (final entry in {
        'Reports': UserProfileTab.reportsBy,
        'Moderation history': UserProfileTab.moderationHistory,
        'Events organized': UserProfileTab.eventsOrganized,
        'Events joined': UserProfileTab.eventsJoined,
      }.entries) {
        await tester.tap(find.text(entry.key));
        await settle(tester);
        verify(
          () => loadTab(LoadUserTabParams(userId: 'user-1', tab: entry.value)),
        ).called(1);
      }
    });

    testWidgets('an empty tab, a failing tab and a 403 tab have own states', (
      tester,
    ) async {
      answer(Right(opened(UserPrivacyLevel.basic)));
      when(() => loadTab(any())).thenAnswer(
        (_) async => Right(tabPage(const [])),
      );
      await pump(tester, caseId: 'c');
      expect(find.text('Nothing here'), findsOneWidget);

      when(() => loadTab(any())).thenAnswer(
        (_) async => Left(_failure(500, 'INTERNAL')),
      );
      await tester.tap(find.text('Reports'));
      await settle(tester);
      expect(find.text('This list could not be loaded'), findsOneWidget);
      expect(find.text('Aigerim S.'), findsOneWidget);

      when(() => loadTab(any())).thenAnswer(
        (_) async => Left(_failure(403, 'FORBIDDEN')),
      );
      await tester.tap(find.text('Events organized'));
      await settle(tester);
      expect(find.text('Not available for your role'), findsOneWidget);
    });
  });

  group('Apply action', () {
    testWidgets('opens the action route in one step', (tester) async {
      AdminUserActionRouteContract? opened_;
      registry.register<AdminUserActionRouteContract>((c) => opened_ = c);
      answer(Right(opened(UserPrivacyLevel.basic)));
      await pump(tester);
      await tester.tap(find.text('Authority request'));
      await settle(tester);
      await tester.tap(find.text('Open profile'));
      await settle(tester);
      await tester.tap(find.text('Apply action'));
      expect(opened_, const AdminUserActionRouteContract(userId: 'user-1'));
    });

    testWidgets('is hidden for support, from a case and without a route', (
      tester,
    ) async {
      registry.register<AdminUserActionRouteContract>((_) {});
      answer(Right(opened(UserPrivacyLevel.basic, canApply: false)));
      await pump(tester, caseId: 'c');
      expect(find.text('Apply action'), findsNothing);
    });

    testWidgets('is hidden when the profile is opened from a case', (
      tester,
    ) async {
      registry.register<AdminUserActionRouteContract>((_) {});
      answer(Right(opened(UserPrivacyLevel.basic)));
      await pump(tester, caseId: 'c');
      expect(find.text('Apply action'), findsNothing);
    });

    testWidgets('is hidden while no module registered it', (tester) async {
      answer(Right(opened(UserPrivacyLevel.basic)));
      await pump(tester, caseId: 'c');
      expect(find.text('Apply action'), findsNothing);
    });
  });
}
