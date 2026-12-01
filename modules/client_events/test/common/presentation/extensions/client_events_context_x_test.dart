import 'package:client_events/gen/assets.gen.dart';
import 'package:client_events/gen/l10n/client_events_localizations.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('exposes generated localization and assets', (tester) async {
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: const [
          DefaultWidgetsLocalizations.delegate,
          ClientEventsLocalizations.delegate,
        ],
        child: Builder(
          builder: (context) {
            expect(context.l10n, isA<ClientEventsLocalizations>());
            expect(context.assets, same(Assets.clientEvents));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });
}
