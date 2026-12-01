import 'package:admin_app/gen/l10n/admin_app_localizations.dart';
import 'package:admin_app/src/common/presentation/widgets/talker_dock_swap_button.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';

void main() {
  usePackageAssets();

  Future<void> pump(
    WidgetTester tester, {
    required bool dockedRight,
    required VoidCallback onPressed,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: KezinTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
        AdminAppLocalizations.delegate,
      ],
      supportedLocales: AdminAppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: TalkerDockSwapButton(
            dockedRight: dockedRight,
            label: 'Move the dock',
            onPressed: onPressed,
          ),
        ),
      ),
    ),
  );

  testWidgets('is a named Kezin icon button that points where the dock goes', (
    tester,
  ) async {
    var pressed = 0;
    await pump(tester, dockedRight: true, onPressed: () => pressed++);

    final button = tester.widget<KezinIconButton>(find.byType(KezinIconButton));
    expect(button.icon, KezinIcons.arrowBack);
    expect(button.semanticLabel, 'Move the dock');
    await tester.tap(find.byType(KezinIconButton));
    expect(pressed, 1);

    await pump(tester, dockedRight: false, onPressed: () {});
    expect(
      tester.widget<KezinIconButton>(find.byType(KezinIconButton)).icon,
      KezinIcons.arrowForward,
    );
  });
}
