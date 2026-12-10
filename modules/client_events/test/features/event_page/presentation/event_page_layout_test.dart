import 'package:client_test_support/client_test_support.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/event_page_ui_support.dart';

const _longTitle =
    'Воскресная прогулка на Кок-Жайляу с пикником, играми и чаепитием '
    'для всех желающих знакомиться и общаться';
const _longReason =
    'Посещаемость ниже 50 % после пяти подтверждений: запись возможна только '
    'по заявке, организатор рассмотрит её отдельно';

FakeEvent _seedLong(FakeEvent event) => event
  ..title = _longTitle
  ..organizerName = 'Aigerim Nurlanovna Sadykova-Bekova'
  ..locationAddress =
      'Республика Казахстан, город Алматы, Медеуский район, '
      'урочище Кок-Жайляу, тропа к смотровой площадке'
  ..meetingAddress =
      'Парковка катка «Медеу», вход со стороны проспекта Достык, '
      'у главных ворот'
  ..restrictionLabel = 'Только для женщин, 25–35 лет'
  ..description =
      'Лёгкая прогулка с пикником на вершине. Возьмите воду, удобную обувь '
          'и хорошее настроение. ' *
      6;

/// The event page at the narrowest phone and at large text, in en, ru and kk,
/// with long names, addresses and reasons: no overflow, no exception.
void main() {
  testClientLayouts('guest on an Open event', (tester, layout) async {
    final env = await ClientFakeEnvironment.create();
    addTearDown(env.dispose);
    _seedLong(eventWorld.seedEvent());
    await layout.pump(tester, routes: eventPageRoutes, path: '/event/e-1');
  });

  testClientLayouts('pending request under a reliability restriction', (
    tester,
    layout,
  ) async {
    final env = await ClientFakeEnvironment.create(
      viewer: const ClientViewer.signedIn(),
    );
    addTearDown(env.dispose);
    _seedLong(eventWorld.seedEvent(relation: FakeEventRelation.pending))
        .reliabilityRestriction = (
      reason: _longReason,
      appealable: true,
    );
    await layout.pump(tester, routes: eventPageRoutes, path: '/event/e-1');
  });

  testClientLayouts('going, with the invitation notice and many members', (
    tester,
    layout,
  ) async {
    final env = await ClientFakeEnvironment.create(
      viewer: const ClientViewer.signedIn(),
    );
    addTearDown(env.dispose);
    _seedLong(
      eventWorld.seedEvent(
        relation: FakeEventRelation.going,
        startAt: eventWorld.now().add(const Duration(hours: 10)),
        capacity: 60,
        others: [
          for (var i = 0; i < 12; i++)
            (
              userId: 'p-$i',
              name: 'Участник с очень длинным именем номер $i Алматинский',
            ),
        ],
      ),
    ).invitation = (
      invitationId: 'inv-1',
      senderId: 'u-30',
      senderName: 'Аружан Нурлановна Сыздыкова-Бекова',
    );
    await layout.pump(tester, routes: eventPageRoutes, path: '/event/e-1');
  });

  testClientLayouts('organizer of a Private Event', (tester, layout) async {
    final env = await ClientFakeEnvironment.create(
      viewer: const ClientViewer.signedIn(),
    );
    addTearDown(env.dispose);
    _seedLong(
      eventWorld.seedEvent(
        type: 'private',
        relation: FakeEventRelation.organizer,
      ),
    );
    await layout.pump(tester, routes: eventPageRoutes, path: '/event/e-1');
  });

  testClientLayouts('cancelled event with a long reason', (
    tester,
    layout,
  ) async {
    final env = await ClientFakeEnvironment.create(
      viewer: const ClientViewer.signedIn(),
    );
    addTearDown(env.dispose);
    _seedLong(
      eventWorld.seedEvent(
        state: 'cancelled',
        cancelReasonLabel:
            'Организатор отменил встречу из-за плохой погоды и закрытия '
            'тропы по распоряжению служб парка',
      ),
    );
    await layout.pump(tester, routes: eventPageRoutes, path: '/event/e-1');
  });
}
