import 'package:client_notifications/src/features/push/domain/repositories/push_prompt_store.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The answers on the device's [LocalStorage]; they outlive a sign-out, as
/// the OS permission does.
@Singleton(as: PushPromptStore)
class LocalPushPromptStore implements PushPromptStore {
  LocalPushPromptStore(this._storage);

  static const explanationKey = 'push_explanation_shown';
  static const deniedBannerKey = 'push_denied_banner_dismissed';

  final LocalStorage _storage;

  @override
  Future<bool> explanationShown() => _storage.containsKey(key: explanationKey);

  @override
  Future<void> markExplanationShown() =>
      _storage.write(key: explanationKey, value: 'true');

  @override
  Future<bool> deniedBannerDismissed() =>
      _storage.containsKey(key: deniedBannerKey);

  @override
  Future<void> markDeniedBannerDismissed() =>
      _storage.write(key: deniedBannerKey, value: 'true');
}
