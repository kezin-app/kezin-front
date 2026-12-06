import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

void main() {
  testWidgets('shows Talker button in a development release build', (
    tester,
  ) async {
    final showTalkerDock = ValueNotifier<bool>(true);
    addTearDown(showTalkerDock.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: SharedLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: DebugOverlay(
          showTalkerDock: showTalkerDock,
          onOpenTalker: () {},
          bannerColor: Colors.blue,
          environment: ' Development ',
          debugMode: false,
          child: const SizedBox(),
        ),
      ),
    );

    expect(find.text('Open Talker'), findsOneWidget);
  });

  testWidgets('hides Talker button in a production release build', (
    tester,
  ) async {
    final showTalkerDock = ValueNotifier<bool>(true);
    addTearDown(showTalkerDock.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: SharedLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: DebugOverlay(
          showTalkerDock: showTalkerDock,
          onOpenTalker: () {},
          bannerColor: Colors.blue,
          environment: 'production',
          debugMode: false,
          child: const SizedBox(),
        ),
      ),
    );

    expect(find.text('Open Talker'), findsNothing);
  });
}
