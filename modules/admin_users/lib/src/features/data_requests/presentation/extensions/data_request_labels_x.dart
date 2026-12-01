import 'package:admin_users/gen/l10n/admin_users_localizations.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:design_system/design_system.dart';
import 'package:intl/intl.dart';

extension DataRequestKindLabelX on DataRequestKind {
  String label(AdminUsersLocalizations l10n) => switch (this) {
    DataRequestKind.export => l10n.dsrKindExport,
    DataRequestKind.deletion => l10n.dsrKindDeletion,
  };
}

extension DataRequestChannelLabelX on DataRequestChannel {
  String label(AdminUsersLocalizations l10n) => switch (this) {
    DataRequestChannel.email => l10n.dsrChannelEmail,
    DataRequestChannel.letter => l10n.dsrChannelLetter,
    DataRequestChannel.phoneCall => l10n.dsrChannelPhoneCall,
    DataRequestChannel.other => l10n.dsrChannelOther,
  };
}

extension DataRequestStatusLabelX on DataRequestStatus {
  String label(AdminUsersLocalizations l10n) => switch (this) {
    DataRequestStatus.awaitingVerification => l10n.dsrStatusAwaiting,
    DataRequestStatus.verified => l10n.dsrStatusVerified,
    DataRequestStatus.executed => l10n.dsrStatusExecuted,
    DataRequestStatus.rejected => l10n.dsrStatusRejected,
  };

  KezinStatusTone get tone => switch (this) {
    DataRequestStatus.awaitingVerification => KezinStatusTone.warning,
    DataRequestStatus.verified => KezinStatusTone.info,
    DataRequestStatus.executed => KezinStatusTone.success,
    DataRequestStatus.rejected => KezinStatusTone.error,
  };
}

extension DataRequestTextX on DataRequest {
  /// The job column: what the request did or may still do. A date is the
  /// server's (`due_on`), never counted here (BRQ-13 R8).
  String jobText(AdminUsersLocalizations l10n) {
    final raw = dueOn;
    final due = raw == null ? null : DateTime.tryParse(raw);
    final date = due == null ? '' : DateFormat.yMd(l10n.localeName).format(due);
    return switch (status) {
      DataRequestStatus.awaitingVerification => l10n.dsrJobAwaiting,
      DataRequestStatus.verified => l10n.dsrJobVerified,
      DataRequestStatus.rejected => l10n.dsrJobRejected,
      DataRequestStatus.executed =>
        kind == DataRequestKind.export
            ? l10n.dsrJobExportStarted(date)
            : l10n.dsrJobDeletionStarted(date),
    };
  }
}
