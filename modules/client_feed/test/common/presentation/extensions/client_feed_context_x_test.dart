import 'package:client_feed/gen/assets.gen.dart';
import 'package:client_feed/gen/l10n/client_feed_localizations.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('exposes generated localization and assets', (tester) async {
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: const [
          DefaultWidgetsLocalizations.delegate,
          ClientFeedLocalizations.delegate,
        ],
        child: Builder(
          builder: (context) {
            expect(context.l10n, isA<ClientFeedLocalizations>());
            expect(context.assets, same(Assets.clientFeed));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });
}
