import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/features/profile/domain/usecases/update_user_profile_use_case.dart';
import 'package:client_profile/src/features/profile/presentation/blocs/user_profile/user_profile_bloc.dart';
import 'package:client_profile/src/features/profile/presentation/blocs/user_profile_edit/user_profile_edit_bloc.dart';
import 'package:client_profile/src/features/profile/presentation/screens/user_profile_edit_screen.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../../design_system/test/support/package_assets.dart';

class _MockUpdate extends Mock implements UpdateUserProfileUseCase {}

class _MockUserProfileBloc extends Mock implements UserProfileBloc {}

final _profile = UserProfile(
  userId: 'u1',
  fullName: 'Aigerim Sadykova',
  phoneNumber: const UserPhoneNumber(
    countryCode: 'KZ',
    dialCode: '+7',
    number: '7001234567',
  ),
  createdAt: DateTime.utc(2026, 11),
  updatedAt: DateTime.utc(2026, 11),
);

/// The country choice of the profile editor (deferred-work L138): the sheet
/// returns the picked country and the edit bloc receives its dial code.
///
/// The OTP sheet is not covered here: the screen never shows the "Verify
/// now" prompt (`showPhoneVerificationPrompt` is not passed to the form),
/// and the bloc's OTP submit is a placeholder.
void main() {
  usePackageAssets();

  late UserProfileEditBloc editBloc;
  late _MockUserProfileBloc profileBloc;

  setUp(() {
    editBloc = UserProfileEditBloc(_MockUpdate());
    profileBloc = _MockUserProfileBloc();
    when(() => profileBloc.state).thenReturn(
      UserProfileState(
        profile: _profile,
        profileStatus: const StateStatus.success(),
      ),
    );
    when(() => profileBloc.stream).thenAnswer((_) => const Stream.empty());
  });

  tearDown(() => editBloc.close());

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<UserProfileBloc>.value(value: profileBloc),
          BlocProvider<UserProfileEditBloc>.value(value: editBloc),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          theme: KezinTheme.light(),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            ClientProfileLocalizations.delegate,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
          ],
          supportedLocales: ClientProfileLocalizations.supportedLocales,
          home: const UserProfileEditScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the form starts from the loaded profile', (tester) async {
    await pump(tester);

    expect(editBloc.state.fullName.value, 'Aigerim Sadykova');
    expect(editBloc.state.phoneNumber.value.countryCode, 'KZ');
  });

  testWidgets('picking a country in the sheet sends it to the bloc and '
      'closes the sheet', (tester) async {
    await pump(tester);

    await tester.tap(find.text('+7').first);
    await tester.pumpAndSettle();
    expect(find.byType(KezinCountryList), findsOneWidget);

    await tester.tap(find.textContaining('United Kingdom'));
    await tester.pumpAndSettle();

    expect(editBloc.state.phoneNumber.value.countryCode, 'GB');
    expect(editBloc.state.phoneNumber.value.dialCode, '+44');
    expect(editBloc.state.phoneNumber.isDirty, isTrue);
    expect(find.byType(KezinCountryList), findsNothing);
  });

  testWidgets('dismissing the sheet keeps the country', (tester) async {
    await pump(tester);

    await tester.tap(find.text('+7').first);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();

    expect(find.byType(KezinCountryList), findsNothing);
    expect(editBloc.state.phoneNumber.value.countryCode, 'KZ');
    expect(editBloc.state.phoneNumber.isDirty, isFalse);
  });
}
