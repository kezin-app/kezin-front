import 'package:admin_app/app/app.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../modules/design_system/test/support/package_assets.dart';

void main() {
  usePackageAssets();

  _contrastTests();

  setUp(() async {
    await sl.reset();
    final sessionBloc = _MockSessionBloc();
    when(() => sessionBloc.state).thenReturn(const StaffSessionState());
    when(
      () => sessionBloc.stream,
    ).thenAnswer((_) => const Stream<StaffSessionState>.empty());
    when(sessionBloc.close).thenAnswer((_) async {});
    sl
      ..registerFactory<StaffSessionBloc>(() => sessionBloc)
      ..registerSingleton<Talker>(Talker());
  });

  tearDown(sl.reset);

  testWidgets('App uses the light and dark Kezin themes and the system', (
    tester,
  ) async {
    await tester.pumpWidget(const App());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme, KezinTheme.light());
    expect(app.darkTheme, KezinTheme.dark());
    expect(app.themeMode, ThemeMode.system);
    expect(app.locale, isNull);
  });
}

/// WCAG contrast ratio of two opaque colours.
double _contrast(Color a, Color b) {
  final lighter = a.computeLuminance() > b.computeLuminance() ? a : b;
  final darker = identical(lighter, a) ? b : a;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}

void _contrastTests() {
  group('colour contrast of the admin theme (WCAG 1.4.3, 1.4.11)', () {
    for (final entry in {
      'light': KezinTheme.light().colorScheme,
      'dark': KezinTheme.dark().colorScheme,
    }.entries) {
      final scheme = entry.value;
      final surfaces = {
        'surface': scheme.surface,
        'surfaceContainer': scheme.surfaceContainer,
        'surfaceContainerHigh': scheme.surfaceContainerHigh,
        'surfaceContainerHighest': scheme.surfaceContainerHighest,
      };

      test('${entry.key}: text on every surface is at least 4.5:1', () {
        for (final surface in surfaces.entries) {
          for (final text in {
            'onSurface': scheme.onSurface,
            'onSurfaceVariant': scheme.onSurfaceVariant,
            'error (overdue and flags)': scheme.error,
            'primary (text buttons and links)': scheme.primary,
          }.entries) {
            expect(
              _contrast(text.value, surface.value),
              greaterThanOrEqualTo(4.5),
              reason: '${text.key} on ${surface.key}',
            );
          }
        }
      });

      test('${entry.key}: label on a filled action is at least 4.5:1', () {
        expect(
          _contrast(scheme.onPrimary, scheme.primary),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(scheme.onError, scheme.error),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('${entry.key}: the focus ring is at least 3:1 on the page', () {
        expect(
          _contrast(scheme.primary, scheme.surface),
          greaterThanOrEqualTo(3),
        );
      });
    }
  });
}

class _MockSessionBloc extends Mock implements StaffSessionBloc {}
