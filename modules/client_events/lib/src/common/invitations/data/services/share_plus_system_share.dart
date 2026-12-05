import 'package:client_events/src/common/invitations/domain/repositories/system_share.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:share_plus/share_plus.dart';

@Singleton(as: SystemShare)
class SharePlusSystemShare implements SystemShare {
  const SharePlusSystemShare();

  @override
  FutureEither<Unit> share({required String text, String? subject}) => _guard(
    'share',
    () async {
      await SharePlus.instance.share(ShareParams(text: text, subject: subject));
      return unit;
    },
  );

  FutureEither<T> _guard<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.$operation'));
    }
  }
}
