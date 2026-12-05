import 'package:client_app/src/common/client_app_localization_x.dart';
import 'package:client_safety/client_safety.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:shared/shared.dart';

/// The handlers of the actions a request offers (BRQ-02 S8 step 4): "Download"
/// for a ready export (Story 102.10) and "Cancel request" for a pending join
/// request (Story 104.3); Epic 111 registers the reply and the appeal.
///
/// [cancelJoinRequest] cancels the pending request of the event
/// (`participations_cancel_join_request`). A request that is no longer
/// pending (decided, expired or cancelled meanwhile) comes back as the
/// server's code: the request is then read again (true), any other failure is
/// reported.
///
/// [openCase] opens the case with its reasoned reply (`openReply`);
/// [openAppeal] opens the appeal form and completes with true once an appeal
/// was filed, so the request reloads: a report row appeals the reply of its
/// case, a `moderation_decision` row (no case id) appeals the decision.
/// Each is registered only when given.
///
/// [downloadExport] asks for a fresh signed link of the export and opens it.
/// An export that is not ready or expired comes back as the server's code:
/// the request is then read again (true), any other failure is reported.
RequestActionRegistry buildRequestActionRegistry({
  required Future<Either<Failure, Unit>> Function(String exportId)
  downloadExport,
  required Future<Either<Failure, Unit>> Function(String eventId)
  cancelJoinRequest,
  void Function(String caseId)? openCase,
  Future<bool> Function(AppealRouteContract contract)? openAppeal,
}) => RequestActionRegistry()
  ..register(
    RequestActionKind.cancelJoinRequest,
    RequestActionHandler(
      label: (context) => context.l10n.requestActionCancelRequest,
      run: (context, refs) async {
        final eventId = refs.eventId;
        if (eventId == null) return false;
        final result = await cancelJoinRequest(eventId);
        final failure = result.fold<Failure?>(
          (failure) => failure,
          (_) => null,
        );
        if (failure == null) return true;
        final code = failure.details?.errorCode;
        if (code == 'JOIN_REQUEST_NOT_PENDING' ||
            code == 'JOIN_REQUEST_NOT_FOUND') {
          return true;
        }
        throw Exception('Request action failed: ${failure.runtimeType}');
      },
    ),
  )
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
  )
  ..registerReportActions(openCase: openCase, openAppeal: openAppeal);

extension on RequestActionRegistry {
  /// "Open reply" and "Appeal" of a report (Story 111.3).
  void registerReportActions({
    required void Function(String caseId)? openCase,
    required Future<bool> Function(AppealRouteContract contract)? openAppeal,
  }) {
    if (openCase != null) {
      register(
        RequestActionKind.openReply,
        RequestActionHandler(
          label: (context) =>
              ClientSafetyLocalizations.of(context).caseOpenReply,
          run: (context, refs) async {
            final caseId = refs.caseId;
            if (caseId == null) return false;
            openCase(caseId);
            return false;
          },
        ),
      );
    }
    if (openAppeal != null) {
      register(
        RequestActionKind.appeal,
        RequestActionHandler(
          label: (context) => ClientSafetyLocalizations.of(context).caseAppeal,
          run: (context, refs) async {
            final caseId = refs.caseId;
            final decisionId = refs.decisionId;
            if (caseId != null) {
              return openAppeal(
                AppealRouteContract(
                  appealCaseId: caseId,
                  subject: AppealSubject.caseReply,
                ),
              );
            }
            if (decisionId == null) return false;
            return openAppeal(AppealRouteContract(appealCaseId: decisionId));
          },
        ),
      );
    }
  }
}
