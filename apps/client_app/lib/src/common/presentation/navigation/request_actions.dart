import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:shared/shared.dart';

/// The handlers of the actions a request offers (BRQ-02 S8 step 4). This
/// story ships "Download" for a ready export; Epic 104 registers the join
/// request cancel and Epic 111 the reply and the appeal.
///
/// [downloadExport] asks for a fresh signed link of the export and opens it.
/// An export that is not ready or expired comes back as the server's code:
/// the request is then read again (true), any other failure is reported.
RequestActionRegistry buildRequestActionRegistry({
  required Future<Either<Failure, Unit>> Function(String exportId)
  downloadExport,
}) => RequestActionRegistry()
  ..register(
    RequestActionKind.downloadExport,
    RequestActionHandler(
      label: (context) => context.l10n.requestActionDownload,
      run: (context, refs) async {
        final exportId = refs.exportId;
        if (exportId == null) return false;
        final result = await downloadExport(exportId);
        final failure = result.fold<Failure?>(
          (failure) => failure,
          (_) => null,
        );
        if (failure == null) return false;
        final code = failure.details?.errorCode;
        if (code == 'DATA_EXPORT_EXPIRED' || code == 'DATA_EXPORT_NOT_READY') {
          return true;
        }
        throw Exception('Request action failed: ${failure.runtimeType}');
      },
    ),
  );
