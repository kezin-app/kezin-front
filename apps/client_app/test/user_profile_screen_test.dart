import 'package:client_app/src/common/config/localization/app_localization_config.dart';
import 'package:client_app/src/common/presentation/screens/user_profile_screen.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../modules/design_system/test/support/package_assets.dart';

class _MockUserProfileBloc extends Mock implements UserProfileBloc {}

class _MockOwnProfileBloc extends Mock implements OwnProfileBloc {}

void main() {
  usePackageAssets();

  testWidgets('re-tapping the Profile tab scrolls the profile to its top', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = _MockUserProfileBloc();
    when(() => bloc.state).thenReturn(const UserProfileState());
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(bloc.close).thenAnswer((_) async {});
    final ownProfile = _MockOwnProfileBloc();
    // The loading state animates for ever, so the test shows the offline one.
    when(() => ownProfile.state).thenReturn(
      const OwnProfileState(
        status: StateStatus.error(NoConnectionFailure(source: 'test')),
      ),
    );
    when(() => ownProfile.stream).thenAnswer((_) => const Stream.empty());
    when(ownProfile.close).thenAnswer((_) async {});
    final reselection = MainTabReselection();
    addTearDown(reselection.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizationConfig.appLocalizationsDelegates,
        supportedLocales: AppLocalizationConfig.supportedLocales,
        home: MainTabReselectionScope(
          reselection: reselection,
          child: MultiBlocProvider(
            providers: [
              BlocProvider<UserProfileBloc>.value(value: bloc),
              BlocProvider<OwnProfileBloc>.value(value: ownProfile),
            ],
            child: const UserProfileScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final position = tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(CustomScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
    expect(position.pixels, greaterThan(0));

    reselection.reselect();
    await tester.pumpAndSettle();

    expect(position.pixels, 0);
  });
}
