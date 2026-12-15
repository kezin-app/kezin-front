import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/src/features/user_profile/domain/entities/user_access_reason.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_privacy_level.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_request.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_tab.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_tab_page.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_tab_row.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/get_user_profile_use_case.dart';
import 'package:admin_users/src/features/user_profile/domain/usecases/load_user_tab_use_case.dart';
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
import 'package:shared/ui_desktop.dart';

import '../../../helpers/accessibility.dart';
import '../../../helpers/profile_fixtures.dart';
import '../../../helpers/pump_users.dart';
import '../../../helpers/user_fixtures.dart';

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
  late List<String> openedPaths;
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
    openedPaths = [];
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
      wrap: (app) => RepositoryProvider.value(
        value: AdminPathOpener(openedPaths.add),
        child: app,
      ),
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

  testWidgets('the browser tab names the profile by id, not by name', (
    tester,
  ) async {
    answer(Right(opened(UserPrivacyLevel.full)));
    await pump(tester, caseId: 'c');

    final header = tester.widget<KezinAdminPageHeader>(
      find.byType(KezinAdminPageHeader),
    );
    final name = profileOf(UserPrivacyLevel.full).displayName ?? '';
    expect(header.title, name);
    expect(header.documentTitle, isNot(contains(name)));
    expect(
      header.documentTitle,
      'User ${profileOf(UserPrivacyLevel.full).userId.split('-').first}',
    );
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

  group('report and event rows', () {
    UserTabPage rowOf({String? caseId, String? eventId}) => UserTabPage(
      rows: [
        UserTabRow(
          id: 'row-1',
          title: 'Row one',
          at: fixtureNow,
          caseId: caseId,
          eventId: eventId,
        ),
      ],
      page: 1,
      totalPages: 1,
      totalItems: 1,
    );

    Future<void> openRow(
      WidgetTester tester, {
      required String tabLabel,
      required UserTabPage page,
      bool allowed = true,
    }) async {
      when(() => loadTab(any())).thenAnswer((_) async => Right(page));
      answer(
        Right(
          OpenedUserProfile(
            profile: profileOf(UserPrivacyLevel.basic),
            canApplyAction: true,
            canOpenCases: allowed,
            canOpenEvents: allowed,
          ),
        ),
      );
      await pump(tester, caseId: 'c');
      await tester.ensureVisible(find.text(tabLabel));
      await tester.tap(find.text(tabLabel));
      await settle(tester);
      await tester.ensureVisible(find.text('Row one'));
      await tester.tap(find.text('Row one'));
      await settle(tester);
    }

    testWidgets('a report row opens its case', (tester) async {
      await openRow(
        tester,
        tabLabel: 'Reports',
        page: rowOf(caseId: 'case-9'),
      );
      expect(openedPaths, [AdminModerationPaths.caseOf('case-9')]);
    });

    testWidgets('an event row opens the event card', (tester) async {
      await openRow(
        tester,
        tabLabel: 'Events joined',
        page: rowOf(eventId: 'event-9'),
      );
      expect(openedPaths, [AdminEventsPaths.eventOf('event-9')]);
    });

    testWidgets('a role that may not open it gets a plain row', (tester) async {
      await openRow(
        tester,
        tabLabel: 'Reports',
        page: rowOf(caseId: 'case-9'),
        allowed: false,
      );
      expect(openedPaths, isEmpty);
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
      expect(
        find.textContaining('Privacy policy · version 2.0'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Privacy policy · version 2.1'),
        findsOneWidget,
      );
      expect(find.text('C5 · Marketing'), findsOneWidget);
      expect(find.textContaining('Not given ·'), findsOneWidget);
      expect(find.textContaining(RegExp('^Given ·')), findsNWidgets(2));
    });

    testWidgets('basic shows the masked phone and no consents', (tester) async {
      answer(Right(opened(UserPrivacyLevel.basic)));
      await pump(tester, caseId: 'c');
      expect(find.text('•••• 0001'), findsOneWidget);
      expect(find.text('Consents'), findsNothing);
      expect(find.text('C1 · Personal data'), findsNothing);
    });
  });

  testWidgets('a consent lists its earlier records under its state', (
    tester,
  ) async {
    UserConsent record(int day, String version, {required bool granted}) =>
        UserConsent(
          type: UserConsentType.c2,
          granted: granted,
          recordedAt: DateTime.utc(2026, 11, day),
          documents: [
            UserConsentDocument(
              documentType: 'consent_c2_location',
              version: version,
            ),
          ],
        );
    final profile = profileOf(UserPrivacyLevel.full);
    answer(
      Right(
        OpenedUserProfile(
          profile: UserProfile(
            userId: profile.userId,
            level: profile.level,
            status: profile.status,
            signInMethods: profile.signInMethods,
            phoneVerified: profile.phoneVerified,
            isCommercial: profile.isCommercial,
            createdAt: profile.createdAt,
            stats: profile.stats,
            legalHolds: const [],
            consents: [
              record(2, '1.0', granted: true),
              record(5, '1.1', granted: false),
            ],
          ),
          canApplyAction: true,
        ),
      ),
    );
    await pump(tester, caseId: 'c');

    final value = tester
        .widgetList<Text>(find.textContaining('Earlier records'))
        .single
        .data;
    expect(
      value,
      matches(
        RegExp(
          r'^Not given \(withdrawn\) · .+\n.+ · version 1\.1\n\n'
          r'Earlier records\nGiven · .+\n.+ · version 1\.0$',
        ),
      ),
    );
    // A consent without a record still says so.
    expect(find.text('Not given'), findsNWidgets(2));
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

    testWidgets('a malformed id offers the way back, not a retry', (
      tester,
    ) async {
      answer(Left(_failure(422, 'VALIDATION_FAILED')));
      await pump(tester, caseId: 'c');
      expect(find.text('User not found'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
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
      answer(Right(opened(UserPrivacyLevel.basic)));
      await pump(tester);
      await tester.tap(find.text('Authority request'));
      await settle(tester);
      await tester.tap(find.text('Open profile'));
      await settle(tester);
      await tester.tap(find.text('Apply action'));
      expect(openedPaths, [AdminModerationPaths.userActionOf('user-1')]);
    });

    testWidgets('is hidden for support', (
      tester,
    ) async {
      answer(Right(opened(UserPrivacyLevel.basic, canApply: false)));
      await pump(tester, caseId: 'c');
      expect(find.text('Apply action'), findsNothing);
    });

    testWidgets('is hidden when the profile is opened from a case', (
      tester,
    ) async {
      answer(Right(opened(UserPrivacyLevel.basic)));
      await pump(tester, caseId: 'c');
      expect(find.text('Apply action'), findsNothing);
    });
  });
}
