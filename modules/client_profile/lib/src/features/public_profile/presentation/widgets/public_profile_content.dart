import 'dart:async';

import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/common/presentation/helpers/profile_media.dart';
import 'package:client_profile/src/common/presentation/helpers/profile_presentation.dart';
import 'package:client_profile/src/common/presentation/widgets/profile_tags.dart';
import 'package:client_profile/src/features/public_profile/domain/entities/public_profile.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The loaded public profile (BRQ-02 S1, S2, R1, AC1, AC19): the same layout
/// as the own profile (header, stats, interests, languages) without phone,
/// date of birth, age, exact location or reliability. The header has Back
/// only; tapping the avatar opens it full screen with no action sheet.
class PublicProfileContent extends StatelessWidget {
  const PublicProfileContent({
    required this.profile,
    required this.onBack,
    super.key,
  });

  final PublicProfile profile;
  final VoidCallback onBack;

  /// "More": report or block the person (BRQ-11 S1; never offered for the own
  /// profile, which has its own screen). The entry shows only while the
  /// client app registers the report route.
  void _openMenu(BuildContext context) {
    final registry = RepositoryProvider.of<ClientRouteRegistry>(context);
    final report = ReportRouteContract(
      kind: ReportTargetKind.user,
      targetId: profile.userId,
      subject: profile.displayName,
    );
    final l10n = context.l10n;
    final block = BlockRouteContract(
      userId: profile.userId,
      name: profile.displayName,
      avatarUrl: profile.avatar?.url,
    );
    final items = [
      if (registry.canOpen(report))
        KezinMenuItem(
          label: l10n.publicProfileReport,
          onSelected: () => registry.open(report),
        ),
      if (registry.canOpen(block))
        KezinMenuItem(
          label: l10n.publicProfileBlock(profile.displayName),
          destructive: true,
          onSelected: () => registry.open(block),
        ),
    ];
    if (items.isEmpty) return;
    unawaited(KezinMenu.show(context, items: items));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reputation = profile.reputation;
    final avatarImage = profile.avatar;
    final avatar = profileImageProvider(
      context,
      avatarImage?.url,
      logicalWidth: 128,
    );
    final cover = profileImageProvider(
      context,
      profile.cover?.url,
      logicalWidth: MediaQuery.sizeOf(context).width,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing16,
      children: [
        KezinProfileHeader(
          name: profile.displayName,
          meta: profileMetaText(
            l10n,
            city: profile.city,
            monthsOnPlatform: profile.monthsOnPlatform,
          ),
          commercialLabel: profile.isCommercial
              ? l10n.ownProfileCommercial
              : null,
          avatar: avatar,
          cover: cover,
          coverAlt: profile.cover?.altText,
          onBack: onBack,
          onMore: () => _openMenu(context),
          onAvatarTap: avatarImage == null
              ? null
              : () => viewProfileAvatar(
                  context,
                  title: profile.displayName,
                  url: avatarImage.url,
                  alt: avatarImage.altText,
                ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KezinSpacing.spacing16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing16,
            children: [
              KezinProfileStats(
                created: '${profile.eventsCreated}',
                createdLabel: l10n.ownProfileEventsCreated,
                attended: '${profile.eventsAttended}',
                attendedLabel: l10n.ownProfileEventsAttended,
                reputation: reputation == null
                    ? null
                    : profileReputation(
                        l10n,
                        attendanceRatePercent: reputation.attendanceRatePercent,
                        cancellations90d: reputation.cancellations90d,
                        forceMajeureCancellations90d:
                            reputation.forceMajeureCancellations90d,
                        rateLabel: l10n.publicProfileRateLabel,
                      ),
              ),
              ProfileTags(
                title: l10n.ownProfileInterestsTitle,
                tags: profile.interests,
              ),
              ProfileTags(
                title: l10n.ownProfileLanguagesTitle,
                tags: [
                  for (final code in profile.languages) code.languageName(l10n),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
