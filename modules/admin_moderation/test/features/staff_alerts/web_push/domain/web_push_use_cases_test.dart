import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/entities/web_push_status.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/usecases/disable_staff_web_push_use_case.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/usecases/dismiss_staff_web_push_prompt_use_case.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/usecases/enable_staff_web_push_use_case.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/usecases/set_up_staff_web_push_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

import '../../../../helpers/web_push_fakes.dart';

class _Session implements AdminStaffSessionContract {
  _Session(this.staff);

  AdminCurrentStaff? staff;

  @override
  AdminCurrentStaff? get currentStaff => staff;

  @override
  Stream<AdminCurrentStaff?> get currentStaffChanges =>
      const Stream<AdminCurrentStaff?>.empty();
}

const _moderator = AdminCurrentStaff(
  userId: 'staff-1',
  email: 'm@example.test',
  displayName: 'Moderator',
  role: AdminStaffRole.moderator,
);

WebPushStatus _status(Either<Failure, WebPushStatus> result) =>
    result.getOrElse(() => throw StateError('failed'));

void main() {
  late FakeWebPushGateway gateway;
  late FakePushTokenRepository repository;
  late _Session session;

  setUp(() {
    gateway = FakeWebPushGateway();
    repository = FakePushTokenRepository();
    session = _Session(_moderator);
  });

  group('SetUpStaffWebPushUseCase', () {
    SetUpStaffWebPushUseCase build() =>
        SetUpStaffWebPushUseCase(gateway, repository, session);

    test('not asked and not explained: the explanation is needed', () async {
      final status = _status(await build()(const NoParams()));
      expect(status, WebPushStatus.needsPrompt);
      // The browser is never asked here.
      expect(gateway.requests, 0);
      expect(repository.registered, isNull);
    });

    test(
      'not asked but already explained: not shown on every sign-in',
      () async {
        gateway.promptShown = true;
        expect(
          _status(await build()(const NoParams())),
          WebPushStatus.dismissed,
        );
      },
    );

    test('granted: registers this browser token', () async {
      gateway.current = WebPushPermission.granted;
      expect(
        _status(await build()(const NoParams())),
        WebPushStatus.registered,
      );
      expect(repository.registered, 'fcm-token-1');
    });

    test('granted but no token: failed, the list still works', () async {
      gateway
        ..current = WebPushPermission.granted
        ..tokenValue = null;
      expect(_status(await build()(const NoParams())), WebPushStatus.failed);
      expect(repository.registered, isNull);
    });

    test('granted but the server refuses the token: failed', () async {
      gateway.current = WebPushPermission.granted;
      repository.registerFailure = const UnknownFailure(source: 't');
      expect(_status(await build()(const NoParams())), WebPushStatus.failed);
    });

    test('denied: shows as denied, no request', () async {
      gateway.current = WebPushPermission.denied;
      expect(_status(await build()(const NoParams())), WebPushStatus.denied);
      expect(repository.registered, isNull);
    });

    test('unsupported browser', () async {
      gateway.current = WebPushPermission.unsupported;
      expect(
        _status(await build()(const NoParams())),
        WebPushStatus.unsupported,
      );
    });

    test(
      'not signed in: nothing is read and the permission not asked',
      () async {
        session.staff = null;
        final result = await build()(const NoParams());
        expect(result.isLeft(), isTrue);
        expect(gateway.requests, 0);
      },
    );
  });

  group('EnableStaffWebPushUseCase', () {
    EnableStaffWebPushUseCase build() =>
        EnableStaffWebPushUseCase(gateway, repository, session);

    test(
      'granted: the explanation counts as shown and the token is registered',
      () async {
        expect(
          _status(await build()(const NoParams())),
          WebPushStatus.registered,
        );
        expect(gateway.requests, 1);
        expect(gateway.promptShown, isTrue);
        expect(repository.registered, 'fcm-token-1');
      },
    );

    test('denied in the browser prompt', () async {
      gateway.afterRequest = WebPushPermission.denied;
      expect(_status(await build()(const NoParams())), WebPushStatus.denied);
      expect(repository.registered, isNull);
    });

    test('prompt closed without an answer', () async {
      gateway.afterRequest = WebPushPermission.notAsked;
      expect(_status(await build()(const NoParams())), WebPushStatus.dismissed);
    });

    test('never prompts when signed out', () async {
      session.staff = null;
      expect((await build()(const NoParams())).isLeft(), isTrue);
      expect(gateway.requests, 0);
    });
  });

  test(
    '"Not now" marks the explanation as shown and does not prompt',
    () async {
      final result = await DismissStaffWebPushPromptUseCase(gateway)(
        const NoParams(),
      );
      expect(_status(result), WebPushStatus.dismissed);
      expect(gateway.promptShown, isTrue);
      expect(gateway.requests, 0);
    },
  );

  group('DisableStaffWebPushUseCase', () {
    test('unregisters on the server and drops the browser token', () async {
      repository.registered = 'fcm-token-1';
      await DisableStaffWebPushUseCase(gateway, repository)(const NoParams());
      expect(repository.registered, isNull);
      expect(repository.unregisterCalls, 1);
      expect(gateway.tokenDeleted, isTrue);
    });

    test('a refused unregistration never blocks signing out', () async {
      repository.unregisterFailure = const UnknownFailure(source: 't');
      final result = await DisableStaffWebPushUseCase(
        gateway,
        repository,
      )(const NoParams());
      expect(result.isRight(), isTrue);
      expect(gateway.tokenDeleted, isTrue);
    });
  });
}
