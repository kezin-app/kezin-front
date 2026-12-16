import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_moderation/src/features/staff_alerts/domain/entities/staff_alert.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/entities/staff_alert_links.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/repositories/staff_alert_repository.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/usecases/get_unread_staff_alert_count_use_case.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/usecases/list_staff_alerts_use_case.dart';
import 'package:admin_moderation/src/features/staff_alerts/domain/usecases/mark_staff_alert_read_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../../helpers/staff_alert_fixtures.dart';

class _MockRepository extends Mock implements StaffAlertRepository {}

class _MockSession extends Mock implements AdminStaffSessionContract {}

AdminCurrentStaff _staff(AdminStaffRole role) => AdminCurrentStaff(
  userId: 'staff-1',
  email: 's@example.test',
  displayName: 'S',
  role: role,
);

void main() {
  late _MockRepository repository;
  late _MockSession session;

  setUp(() {
    repository = _MockRepository();
    session = _MockSession();
    when(() => session.currentStaff).thenReturn(_staff(AdminStaffRole.admin));
    when(
      () => repository.list(
        page: any(named: 'page'),
        limit: any(named: 'limit'),
        unreadOnly: any(named: 'unreadOnly'),
        background: any(named: 'background'),
      ),
    ).thenAnswer(
      (_) async => Right(
        staffAlertPage([
          staffAlert(link: null),
          staffAlert(
            id: 'alert-2',
            type: StaffAlertType.incidentDeadline75,
            objectType: StaffAlertObjectType.incident,
            objectId: 'incident-1',
            link: null,
          ),
          staffAlert(
            id: 'alert-3',
            type: StaffAlertType.dailyUsersThreshold,
            objectType: StaffAlertObjectType.kzUserCount,
            objectId: null,
            link: null,
          ),
        ], unread: 3),
      ),
    );
  });

  group('StaffAlertLinks', () {
    test('an alert about a case leads to the case for every role', () {
      for (final role in AdminStaffRole.values) {
        expect(
          StaffAlertLinks.resolve(staffAlert(link: null), role),
          StaffAlertLink.caseItem,
        );
      }
    });

    test(
      'an incident and the user counter lead only where the role may go',
      () {
        final incident = staffAlert(
          type: StaffAlertType.incidentDeadline75,
          objectType: StaffAlertObjectType.incident,
          objectId: 'i',
          link: null,
        );
        final count = staffAlert(
          type: StaffAlertType.dailyUsersThreshold,
          objectType: StaffAlertObjectType.kzUserCount,
          objectId: null,
          link: null,
        );
        expect(
          StaffAlertLinks.resolve(incident, AdminStaffRole.admin),
          StaffAlertLink.incident,
        );
        expect(
          StaffAlertLinks.resolve(incident, AdminStaffRole.moderator),
          isNull,
        );
        expect(
          StaffAlertLinks.resolve(count, AdminStaffRole.moderator),
          StaffAlertLink.userCount,
        );
        expect(StaffAlertLinks.resolve(count, AdminStaffRole.support), isNull);
      },
    );

    test(
      'an age review alert leads to the age reviews; no object, no link',
      () {
        expect(
          StaffAlertLinks.resolve(
            staffAlert(
              type: StaffAlertType.ageReviewQueued,
              objectType: StaffAlertObjectType.user,
              objectId: null,
              link: null,
            ),
            AdminStaffRole.moderator,
          ),
          StaffAlertLink.ageReviews,
        );
        expect(
          StaffAlertLinks.resolve(
            staffAlert(objectId: null, link: null),
            AdminStaffRole.admin,
          ),
          isNull,
        );
      },
    );

    test('an unknown wire type maps to unknown', () {
      expect(StaffAlertType.fromValue('something_new'), StaffAlertType.unknown);
      expect(
        StaffAlertType.fromValue('incident_registered'),
        StaffAlertType.incidentRegistered,
      );
    });
  });

  group('ListStaffAlertsUseCase', () {
    test('sets the link of each alert for the signed-in role', () async {
      final useCase = ListStaffAlertsUseCase(repository, session);
      final page = (await useCase(const ListStaffAlertsParams())).getOrElse(
        () => throw StateError('failed'),
      );
      expect(page.unreadCount, 3);
      expect(page.items.map((alert) => alert.link), [
        StaffAlertLink.caseItem,
        StaffAlertLink.incident,
        StaffAlertLink.userCount,
      ]);
    });

    test('a moderator gets the incident alert without a link', () async {
      when(() => session.currentStaff)
          .thenReturn(_staff(AdminStaffRole.moderator));
      final page = (await ListStaffAlertsUseCase(repository, session)(
        const ListStaffAlertsParams(),
      )).getOrElse(() => throw StateError('failed'));
      expect(page.items[1].link, isNull);
      expect(page.items[0].link, StaffAlertLink.caseItem);
    });

    test('nobody signed in makes no request', () async {
      when(() => session.currentStaff).thenReturn(null);
      final result = await ListStaffAlertsUseCase(repository, session)(
        const ListStaffAlertsParams(),
      );
      expect(result.isLeft(), isTrue);
      verifyNever(
        () => repository.list(
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          unreadOnly: any(named: 'unreadOnly'),
        ),
      );
    });

    test(
      'a page below 1 asks for page 1 and unread only is passed on',
      () async {
        await ListStaffAlertsUseCase(repository, session)(
          const ListStaffAlertsParams(page: 0, unreadOnly: true),
        );
        verify(
          () => repository.list(page: 1, unreadOnly: true),
        ).called(1);
      },
    );
  });

  group('MarkStaffAlertReadUseCase', () {
    test('marks the alert read and keeps the role link', () async {
      when(() => repository.markRead('alert-1')).thenAnswer(
        (_) async => Right(staffAlert(read: true, link: null)),
      );
      final alert = (await MarkStaffAlertReadUseCase(repository, session)(
        ' alert-1 ',
      )).getOrElse(() => throw StateError('failed'));
      expect(alert.isUnread, isFalse);
      expect(alert.link, StaffAlertLink.caseItem);
    });

    test('a blank id is refused before any request', () async {
      final result = await MarkStaffAlertReadUseCase(repository, session)('  ');
      expect(
        result.fold((f) => (f as AdminApiFailure).errorCode, (_) => null),
        'VALIDATION_ERROR',
      );
      verifyNever(() => repository.markRead(any()));
    });

    test('support may mark its own alerts read', () async {
      when(() => session.currentStaff)
          .thenReturn(_staff(AdminStaffRole.support));
      when(() => repository.markRead(any())).thenAnswer(
        (_) async => Right(staffAlert(read: true)),
      );
      final result = await MarkStaffAlertReadUseCase(repository, session)('a');
      expect(result.isRight(), isTrue);
    });
  });

  group('GetUnreadStaffAlertCountUseCase', () {
    test('asks for one unread alert and returns the server count', () async {
      final count = (await GetUnreadStaffAlertCountUseCase(
        repository,
        session,
      )(const NoParams())).getOrElse(() => -1);
      expect(count, 3);
      verify(
        () => repository.list(
          page: 1,
          limit: 1,
          unreadOnly: true,
          background: true,
        ),
      ).called(1);
    });

    test('nobody signed in makes no request', () async {
      when(() => session.currentStaff).thenReturn(null);
      final result = await GetUnreadStaffAlertCountUseCase(
        repository,
        session,
      )(const NoParams());
      expect(result.isLeft(), isTrue);
    });
  });
}
