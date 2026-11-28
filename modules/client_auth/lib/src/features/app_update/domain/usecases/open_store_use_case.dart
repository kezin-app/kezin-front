import 'package:client_auth/src/features/app_update/domain/failures/app_store_unavailable_failure.dart';
import 'package:client_auth/src/features/app_update/domain/repositories/store_opener.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Opens the store page at the `store_url` [String?] of the version gate
/// (BRQ-01 S9.3). A missing or unusable URL, or a launch that fails, is an
/// [AppStoreUnavailableFailure] (A24).
@lazySingleton
class OpenStoreUseCase extends UseCase<Unit, String?> {
  OpenStoreUseCase(this._opener);

  /// Only web pages and the store schemes are launched; the URL comes from
  /// the server.
  static const _schemes = {'https', 'http', 'itms-apps', 'market'};

  final StoreOpener _opener;

  @override
  FutureEither<Unit> call(String? params) async {
    final failure = Left<Failure, Unit>(
      AppStoreUnavailableFailure(source: '$runtimeType'),
    );
    final url = params == null ? null : Uri.tryParse(params.trim());
    if (url == null || !_schemes.contains(url.scheme.toLowerCase())) {
      return failure;
    }
    try {
      return await _opener.open(url) ? const Right(unit) : failure;
    } on Object {
      return failure;
    }
  }
}
