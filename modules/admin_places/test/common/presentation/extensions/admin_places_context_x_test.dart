import 'package:admin_places/gen/assets.gen.dart';
import 'package:admin_places/gen/l10n/admin_places_localizations.dart';
import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('exposes generated localization and assets', (tester) async {
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: const [
          DefaultWidgetsLocalizations.delegate,
          AdminPlacesLocalizations.delegate,
        ],
        child: Builder(
          builder: (context) {
            expect(context.l10n, isA<AdminPlacesLocalizations>());
            expect(context.assets, same(Assets.adminPlaces));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });
}
