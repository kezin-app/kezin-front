import 'dart:async';

import 'package:client_app/src/common/presentation/navigation/report_outbox.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The queue of reports made without a network is sent when the network is
/// back (BRQ-11 S1, A5; Story 111.1): at start, every minute and when the app
/// returns to the foreground, only for a signed-in user, one run at a time,
/// and a failing run leaves the queue for the next one.
/// A widget test that stops the outbox timer before the framework checks
/// that no timer is pending.
void scenario(
  String description,
  Future<void> Function(WidgetTester tester) body,
) => testWidgets(description, (tester) async {
  try {
    await body(tester);
  } finally {
    _stop();
  }
});

final List<ReportOutbox> _running = [];

ReportOutbox _track(ReportOutbox outbox) {
  _running.add(outbox);
  return outbox;
}

void _stop() {
  for (final outbox in _running) {
    outbox.dispose();
  }
  _running.clear();
}

void main() {
  late bool signedIn;
  late int flushes;
  late List<List<String>> announced;
  late List<String> nextAnswer;
  Completer<List<String>>? gate;
  late ReportOutbox outbox;

  setUp(() {
    signedIn = true;
    flushes = 0;
    announced = [];
    nextAnswer = [];
    gate = null;
    outbox = _track(
      ReportOutbox(
        isSignedIn: () => signedIn,
        flush: () async {
          flushes++;
          final held = gate;
          if (held != null) return held.future;
          return nextAnswer;
        },
        onSent: announced.add,
      ),
    );
  });

  Future<void> resume(WidgetTester tester) async {
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
  }

  scenario('a signed-in user: the queue is sent at the start and the case '
      'numbers are announced', (tester) async {
    nextAnswer = ['R-101', 'R-102'];

    outbox.start();
    await tester.pump();

    expect(flushes, 1);
    expect(announced, [
      ['R-101', 'R-102'],
    ]);
  });

  scenario('an empty queue announces nothing', (tester) async {
    outbox.start();
    await tester.pump();

    expect(flushes, 1);
    expect(announced, isEmpty);
  });

  scenario('a guest sends nothing, at the start, every minute or on '
      'return', (tester) async {
    signedIn = false;
    outbox.start();
    await tester.pump(const Duration(minutes: 3));
    await resume(tester);

    expect(flushes, 0);
  });

  scenario('it runs again every minute', (tester) async {
    outbox.start();
    await tester.pump();
    expect(flushes, 1);

    await tester.pump(const Duration(minutes: 1));
    expect(flushes, 2);
    await tester.pump(const Duration(minutes: 1));
    expect(flushes, 3);
  });

  scenario('it runs when the app returns to the foreground', (
    tester,
  ) async {
    outbox.start();
    await tester.pump();

    await resume(tester);

    expect(flushes, 2);
  });

  scenario('a user who signs in later is served at the next run', (
    tester,
  ) async {
    signedIn = false;
    outbox.start();
    await tester.pump(const Duration(seconds: 30));
    expect(flushes, 0);

    signedIn = true;
    await tester.pump(const Duration(seconds: 30));

    expect(flushes, 1);
  });

  scenario('a run that is still sending blocks the next one', (
    tester,
  ) async {
    gate = Completer<List<String>>();
    outbox.start();
    await tester.pump();
    expect(flushes, 1);

    await tester.pump(const Duration(minutes: 1));
    await resume(tester);
    expect(flushes, 1, reason: 'one run at a time');

    gate!.complete(['R-7']);
    await tester.pump();
    expect(announced, [
      ['R-7'],
    ]);

    gate = null;
    await tester.pump(const Duration(minutes: 1));
    expect(flushes, 2);
  });

  scenario('a failing run is swallowed and the next one tries again', (
    tester,
  ) async {
    var calls = 0;
    final failing = _track(
      ReportOutbox(
        isSignedIn: () => true,
        flush: () async {
          calls++;
          if (calls == 1) throw StateError('offline');
          return ['R-9'];
        },
        onSent: announced.add,
      ),
    );

    failing.start();
    await tester.pump();
    expect(announced, isEmpty);

    await tester.pump(const Duration(minutes: 1));
    expect(announced, [
      ['R-9'],
    ]);
  });

  scenario('after dispose nothing runs', (tester) async {
    outbox.start();
    await tester.pump();
    outbox.dispose();

    await tester.pump(const Duration(minutes: 3));
    await resume(tester);

    expect(flushes, 1);
  });
}
