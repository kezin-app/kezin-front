import 'package:client_notifications/src/features/push/domain/entities/push_permission.dart';
import 'package:client_notifications/src/features/push/domain/entities/push_prompt.dart';
import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:client_notifications/src/features/push/domain/repositories/push_prompt_store.dart';
import 'package:client_notifications/src/features/push/domain/usecases/sync_push_token_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// "Turn on" in the explanation (BRQ-10 S1 step 3): opens the OS permission
/// dialog, then registers this device's token with the answer, so a denied
/// device still gets its items in the center (A1). The explanation counts
/// as answered either way. Returns what the center shows next: nothing, or
/// the denied banner.
@lazySingleton
class EnablePushUseCase extends UseCase<PushPrompt, NoParams> {
  EnablePushUseCase(this._gateway, this._store, this._sync);

  final PushGateway _gateway;
  final PushPromptStore _store;
  final SyncPushTokenUseCase _sync;

  @override
  FutureEither<PushPrompt> call(NoParams params) async {
    final PushPermission permission;
    try {
      await _store.markExplanationShown();
      permission = await _gateway.requestPermission();
    } on Object {
      return const Right(PushPrompt.none);
    }
    await _sync(const SyncPushTokenParams());
    return Right(
      permission == PushPermission.denied ? PushPrompt.denied : PushPrompt.none,
    );
  }
}
