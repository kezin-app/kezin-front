import 'package:client_events/gen/l10n/client_events_localizations.dart';
import 'package:client_events/src/features/event_page/domain/failures/participation_failure.dart';
import 'package:client_events/src/features/event_page/presentation/extensions/participation_failure_text_x.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<String> _messageFor(
  WidgetTester tester,
  ParticipationFailureReason reason,
) async {
  late String message;
  await tester.pumpWidget(
    Localizations(
      locale: const Locale('en'),
      delegates: ClientEventsLocalizations.localizationsDelegates,
      child: Builder(
        builder: (context) {
          message = ParticipationFailure(
            reason: reason,
            source: 'test',
          ).participationMessage(context);
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return message;
}

void main() {
  testWidgets('a refused confirmation has its own text', (tester) async {
    final message = await _messageFor(
      tester,
      ParticipationFailureReason.confirmationWindow,
    );

    expect(
      message,
      'You can confirm only within 24 hours before the start.',
    );
  });

  testWidgets('a not joinable event keeps the generic text', (tester) async {
    final message = await _messageFor(
      tester,
      ParticipationFailureReason.notJoinable,
    );

    expect(message, 'You cannot join this event now.');
  });
}
