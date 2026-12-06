import 'dart:async';

import 'package:client_app/src/common/presentation/navigation/save_pending_intent_writer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  const intent = PendingAction(type: PendingAction.createEventType);

  test('write completes once the intent is saved', () async {
    final saved = <PendingIntent>[];
    final gate = Completer<void>();
    final writer = SavePendingIntentWriter(
      save: (value) async {
        await gate.future;
        saved.add(value);
      },
    );

    var done = false;
    unawaited(writer.write(intent).then((_) => done = true));
    await pumpEventQueue();
    expect(done, isFalse);

    gate.complete();
    await pumpEventQueue();

    expect(saved, [intent]);
    expect(done, isTrue);
  });

  test('a failing save is reported and does not throw', () async {
    final errors = <Object>[];
    final writer = SavePendingIntentWriter(
      save: (_) async => throw StateError('disk full'),
      onError: (error, _) => errors.add(error),
    );

    await writer.write(intent);

    expect(errors, hasLength(1));
    expect(errors.single, isA<StateError>());
  });

  testWidgets('a hung save lets the flow go on after the timeout', (
    tester,
  ) async {
    final errors = <Object>[];
    final writer = SavePendingIntentWriter(
      save: (_) => Completer<void>().future,
      onError: (error, _) => errors.add(error),
    );

    var done = false;
    unawaited(writer.write(intent).then((_) => done = true));
    await tester.pump(const Duration(seconds: 1));
    expect(done, isFalse);

    await tester.pump(const Duration(seconds: 2));

    expect(done, isTrue);
    expect(errors.single, isA<TimeoutException>());
  });

  test('a second write while one runs is ignored', () async {
    var saves = 0;
    final gate = Completer<void>();
    final writer = SavePendingIntentWriter(
      save: (_) {
        saves++;
        return gate.future;
      },
    );

    final first = writer.write(intent);
    final second = writer.write(intent);
    gate.complete();
    await Future.wait([first, second]);

    expect(saves, 1);
  });

  test('a write after the previous one ended saves again', () async {
    var saves = 0;
    final writer = SavePendingIntentWriter(save: (_) async => saves++);

    await writer.write(intent);
    await writer.write(intent);

    expect(saves, 2);
  });
}
