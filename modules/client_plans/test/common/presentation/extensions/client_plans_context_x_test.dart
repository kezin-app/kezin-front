import 'package:client_plans/gen/assets.gen.dart';
import 'package:client_plans/gen/l10n/client_plans_localizations.dart';
import 'package:client_plans/src/common/presentation/extensions/client_plans_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('exposes generated localization and assets', (tester) async {
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: const [
          DefaultWidgetsLocalizations.delegate,
          ClientPlansLocalizations.delegate,
        ],
        child: Builder(
          builder: (context) {
            expect(context.l10n, isA<ClientPlansLocalizations>());
            expect(context.assets, same(Assets.clientPlans));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });
}
