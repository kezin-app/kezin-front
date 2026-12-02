import 'package:client_attendance/gen/assets.gen.dart';
import 'package:client_attendance/gen/l10n/client_attendance_localizations.dart';
import 'package:client_attendance/src/common/presentation/extensions/client_attendance_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('exposes generated localization and assets', (tester) async {
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: const [
          DefaultWidgetsLocalizations.delegate,
          ClientAttendanceLocalizations.delegate,
        ],
        child: Builder(
          builder: (context) {
            expect(context.l10n, isA<ClientAttendanceLocalizations>());
            expect(context.assets, same(Assets.clientAttendance));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });
}
