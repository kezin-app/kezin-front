import 'package:client_events/src/common/invitations/domain/entities/private_link.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/common/time/almaty_wall_time.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// The link itself with "Copy" and "Share", and what it has done so far
/// (BRQ-07 S3 step 1).
class PrivateLinkCard extends StatelessWidget {
  const PrivateLinkCard({
    required this.link,
    required this.onCopy,
    required this.onShare,
    super.key,
  });

  final PrivateLink link;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final validUntil = almatyWallTime(link.validUntil);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing12,
      children: [
        Text(
          link.url,
          style: context.dsText.bodyLarge?.copyWith(
            color: context.dsColors.onSurface,
          ),
        ),
        Text(
          l10n.privateLinkValidUntil(validUntil, validUntil),
          style: context.dsText.bodySmall?.copyWith(
            color: context.dsColors.onSurfaceVariant,
          ),
        ),
        Text(
          switch (link.maxUses) {
            final max? => l10n.privateLinkUsesOf(link.usesCount, max),
            null => l10n.privateLinkUses(link.usesCount),
          },
          style: context.dsText.bodySmall?.copyWith(
            color: context.dsColors.onSurfaceVariant,
          ),
        ),
        Row(
          spacing: DsSpacing.spacing8,
          children: [
            Expanded(
              child: DsButton(
                label: l10n.privateLinkCopy,
                type: DsButtonType.secondary,
                onPressed: onCopy,
              ),
            ),
            Expanded(
              child: DsButton(
                label: l10n.privateLinkShare,
                onPressed: onShare,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
