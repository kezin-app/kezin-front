import 'package:admin_analytics/gen/assets.gen.dart';
import 'package:admin_analytics/gen/l10n/admin_analytics_localizations.dart';
import 'package:admin_analytics/src/common/presentation/extensions/admin_analytics_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('exposes generated localization and assets', (tester) async {
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: const [
          DefaultWidgetsLocalizations.delegate,
          AdminAnalyticsLocalizations.delegate,
        ],
        child: Builder(
          builder: (context) {
            expect(context.l10n, isA<AdminAnalyticsLocalizations>());
            expect(context.assets, same(Assets.adminAnalytics));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });
}
