import 'package:admin_events/gen/assets.gen.dart';
import 'package:admin_events/gen/l10n/admin_events_localizations.dart';
import 'package:admin_events/src/common/presentation/extensions/admin_events_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('exposes generated localization and assets', (tester) async {
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: const [
          DefaultWidgetsLocalizations.delegate,
          AdminEventsLocalizations.delegate,
        ],
        child: Builder(
          builder: (context) {
            expect(context.l10n, isA<AdminEventsLocalizations>());
            expect(context.assets, same(Assets.adminEvents));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });
}
