import 'package:admin_app/gen/l10n/admin_app_localizations.dart';
import 'package:admin_app/src/common/presentation/widgets/talker_dock_button.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';

void main() {
  usePackageAssets();

  testWidgets('renders a small primary Kezin button and opens Talker', (
    tester,
  ) async {
    var opened = 0;
    await tester.pumpWidget(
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
          body: Center(child: TalkerDockButton(openTalker: () => opened++)),
        ),
      ),
    );

    final button = tester.widget<KezinButton>(find.byType(KezinButton));
    expect(button.type, KezinButtonType.primary);
    expect(button.size, KezinButtonSize.small);
    expect(button.expand, isFalse);
    expect(find.text('Open Talker'), findsOneWidget);

    await tester.tap(find.byType(TalkerDockButton));
    await tester.pump();
    expect(opened, 1);
  });
}
