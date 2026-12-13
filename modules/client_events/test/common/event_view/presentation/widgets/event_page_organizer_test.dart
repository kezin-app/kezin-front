import 'package:client_events/gen/l10n/client_events_localizations.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_organizer_info.dart';
import 'package:client_events/src/common/event_view/presentation/widgets/event_page_organizer.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _organizer = EventOrganizerInfo(
  userId: 'u-9',
  name: 'Aida Nur',
  isCommercial: false,
  eventsCreated: 6,
  eventsAttended: 11,
);

Future<void> _pump(WidgetTester tester, {VoidCallback? onTap}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: KezinTheme.light(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          ClientEventsLocalizations.delegate,
          DesignSystemLocalizations.delegate,
        ],
        supportedLocales: ClientEventsLocalizations.supportedLocales,
        home: Scaffold(
          body: EventPageOrganizer(organizer: _organizer, onTap: onTap),
        ),
      ),
    );

void main() {
  group('EventPageOrganizer', () {
    testWidgets('with onTap the whole block is one action (BRQ-02 AC13)', (
      tester,
    ) async {
      var taps = 0;
      await _pump(tester, onTap: () => taps++);

      expect(find.byType(KezinPressable), findsOneWidget);
      await tester.tap(find.text('Aida Nur · event author'));
      await tester.tap(find.byType(KezinAvatar));
      expect(taps, 2);
    });

    testWidgets('without onTap (the editor preview) it is not an action', (
      tester,
    ) async {
      await _pump(tester);

      expect(find.byType(KezinPressable), findsNothing);
      expect(find.text('Aida Nur · event author'), findsOneWidget);
    });
  });
}
