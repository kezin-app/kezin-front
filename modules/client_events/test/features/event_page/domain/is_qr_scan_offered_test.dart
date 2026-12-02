import 'package:client_events/src/features/event_page/domain/entities/event_viewer.dart';
import 'package:client_events/src/features/event_page/domain/entities/participation_relation.dart';
import 'package:client_events/src/features/event_page/domain/rules/resolve_event_action.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/event_page_fixtures.dart';

void main() {
  final start = fixtureStart;
  final before = start.subtract(const Duration(minutes: 30));

  bool offered({
    required DateTime at,
    required ParticipationRelation relation,
    JoinAvailability join = JoinAvailability.join,
    bool guest = false,
  }) => isQrScanOffered(
    event: eventDetail(
      viewer: guest ? null : viewerState(joinAvailability: join),
    ),
    now: at,
    mine: guest ? null : myParticipation(relation: relation),
  );

  test('a participant scans from start - 1 h to end + 2 h', () {
    const going = ParticipationRelation.going;
    final end = eventDetail().endAt ?? start;
    expect(
      offered(
        at: start.subtract(const Duration(minutes: 61)),
        relation: going,
      ),
      isFalse,
    );
    expect(offered(at: before, relation: going), isTrue);
    expect(
      offered(at: start.add(const Duration(minutes: 10)), relation: going),
      isTrue,
    );
    expect(
      offered(at: end.add(const Duration(hours: 3)), relation: going),
      isFalse,
    );
  });

  test('a user who may join scans only before the start', () {
    const none = ParticipationRelation.none;
    expect(offered(at: before, relation: none), isTrue);
    expect(
      offered(at: start.add(const Duration(minutes: 1)), relation: none),
      isFalse,
    );
    expect(
      offered(at: before, relation: none, join: JoinAvailability.request),
      isFalse,
    );
  });

  test('the Organizer, a waitlisted user and a guest do not scan', () {
    expect(
      offered(at: before, relation: ParticipationRelation.organizer),
      isFalse,
    );
    expect(
      offered(at: before, relation: ParticipationRelation.waitlisted),
      isFalse,
    );
    expect(
      offered(at: before, relation: ParticipationRelation.none, guest: true),
      isFalse,
    );
  });
}
