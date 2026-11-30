import 'package:admin_moderation/admin_moderation.dart';
import 'package:admin_moderation/src/features/staff_alerts/web_push/domain/repositories/staff_push_token_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// A browser stand-in that records what the use cases ask of it.
class FakeWebPushGateway implements StaffWebPushGateway {
  FakeWebPushGateway({
    this.current = WebPushPermission.notAsked,
    this.afterRequest = WebPushPermission.granted,
    this.tokenValue = 'fcm-token-1',
    this.promptShown = false,
  });

  WebPushPermission current;
  WebPushPermission afterRequest;
  String? tokenValue;
  bool promptShown;
  int requests = 0;
  bool tokenDeleted = false;

  @override
  Future<WebPushPermission> permission() async => current;

  @override
  Future<WebPushPermission> requestPermission() async {
    requests++;
    current = afterRequest;
    return afterRequest;
  }

  @override
  Future<String?> token() async => tokenValue;

  @override
  Future<void> deleteToken() async => tokenDeleted = true;

  @override
  Future<bool> wasPromptShown() async => promptShown;

  @override
  Future<void> markPromptShown() async => promptShown = true;
}

/// A server stand-in: the registered token, or a failure to return.
class FakePushTokenRepository implements StaffPushTokenRepository {
  String? registered;
  int unregisterCalls = 0;
  Failure? registerFailure;
  Failure? unregisterFailure;

  @override
  FutureEither<void> register(String token) async {
    final failure = registerFailure;
    if (failure != null) return Left(failure);
    registered = token;
    return const Right(null);
  }

  @override
  FutureEither<void> unregister() async {
    unregisterCalls++;
    final failure = unregisterFailure;
    if (failure != null) return Left(failure);
    registered = null;
    return const Right(null);
  }
}
