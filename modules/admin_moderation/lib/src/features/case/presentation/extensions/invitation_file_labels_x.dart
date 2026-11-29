import 'package:admin_moderation/gen/l10n/admin_moderation_localizations.dart';
import 'package:admin_moderation/src/features/case/domain/entities/invitation_file.dart';

extension InvitationFileStatusLabelX on InvitationFileStatus {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    InvitationFileStatus.open => l10n.inviteFileStatusOpen,
    InvitationFileStatus.decided => l10n.inviteFileStatusDecided,
    InvitationFileStatus.replied => l10n.inviteFileStatusReplied,
    InvitationFileStatus.closed => l10n.inviteFileStatusClosed,
  };
}

extension InvitationFileDecisionLabelX on InvitationFileDecision {
  String label(AdminModerationLocalizations l10n) => switch (this) {
    InvitationFileDecision.noViolation => l10n.inviteFileDecisionNoViolation,
    InvitationFileDecision.warning => l10n.inviteFileDecisionWarning,
    InvitationFileDecision.invitationCooldown =>
      l10n.inviteFileDecisionCooldown,
  };

  String hint(AdminModerationLocalizations l10n) => switch (this) {
    InvitationFileDecision.noViolation => l10n.inviteFileHintNoViolation,
    InvitationFileDecision.warning => l10n.inviteFileHintWarning,
    InvitationFileDecision.invitationCooldown => l10n.inviteFileHintCooldown,
  };
}

extension SenderCooldownLabelX on SenderCooldown {
  String line(AdminModerationLocalizations l10n) => l10n.inviteFileCooldownLine(
    switch (source) {
      SenderCooldownSource.automated => l10n.inviteFileCooldownSourceAutomated,
      SenderCooldownSource.moderator => l10n.inviteFileCooldownSourceModerator,
    },
    active ? l10n.inviteFileCooldownActive : l10n.inviteFileCooldownEnded,
  );
}
