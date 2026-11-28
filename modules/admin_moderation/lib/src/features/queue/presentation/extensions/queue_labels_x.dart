import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/features/queue/domain/entities/queue_item_kind.dart';

extension QueueItemKindLabelX on QueueItemKind {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    QueueItemKind.singleCase => l10n.queueItemCase,
    QueueItemKind.caseGroup => l10n.queueItemCaseGroup,
    QueueItemKind.invitationFile => l10n.queueItemInvitationFile,
  };
}
