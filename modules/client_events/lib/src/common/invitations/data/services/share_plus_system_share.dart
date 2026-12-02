import 'package:client_events/src/common/invitations/domain/repositories/system_share.dart';
import 'package:injectable/injectable.dart';
import 'package:share_plus/share_plus.dart';

@Singleton(as: SystemShare)
class SharePlusSystemShare implements SystemShare {
  const SharePlusSystemShare();

  @override
  Future<void> share({required String text, String? subject}) async {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
  }
}
