// The admin title names the app through the {appName} placeholder (step 7 of
// the brand-free plan, D35): the sidebar brand reads "<name> Admin" in en,
// "<name> Админ" in ru and "<name> Әкімші" in kk, with the name from
// BrandConfig. The word "Admin" comes from the message, so the name passed is
// BrandConfig.appName, not BrandConfig.adminAppName.
import 'package:admin_app/gen/l10n/admin_app_localizations.dart';
import 'package:admin_app/src/shell/admin_sidebar.dart';
import 'package:brand/brand_config.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';

import '../../../../../modules/design_system/test/support/package_assets.dart';

const _titles = {
  'en': 'Admin',
  'ru': 'Админ',
  'kk': 'Әкімші',
};

void main() {
  usePackageAssets();

  test('the brand file is passed to the run', () {
    expect(BrandConfig.appName, isNotEmpty);
  });

  for (final entry in _titles.entries) {
    testWidgets('the sidebar brand reads the name and ${entry.value} '
        '(${entry.key})', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: KezinTheme.light(),
          locale: Locale(entry.key),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
            AdminAppLocalizations.delegate,
          ],
          supportedLocales: AdminAppLocalizations.supportedLocales,
          home: Scaffold(
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AdminSidebar(
                  sections: AdminSection.forRole(AdminStaffRole.support),
                  badges: AdminSectionBadges(),
                  onSectionSelected: (_) {},
                  onCollapsedChanged: (_) {},
                  onSignOut: () {},
                ),
                const Expanded(child: SizedBox()),
              ],
            ),
          ),
        ),
      );
      expect(
        find.text('${BrandConfig.appName} ${entry.value}'),
        findsOneWidget,
      );
    });
  }
}
