import 'package:client_safety/gen/assets.gen.dart';
import 'package:client_safety/gen/l10n/client_safety_localizations.dart';
import 'package:client_safety/src/common/presentation/extensions/client_safety_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('exposes generated localization and assets', (tester) async {
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: const [
          DefaultWidgetsLocalizations.delegate,
          ClientSafetyLocalizations.delegate,
        ],
        child: Builder(
          builder: (context) {
            expect(context.l10n, isA<ClientSafetyLocalizations>());
            expect(context.assets, same(Assets.clientSafety));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });
}
