import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/entities/own_profile_image.dart';
import 'package:client_profile/src/features/own_profile/presentation/helpers/own_profile_presentation_x.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_tags.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_reliability_section.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The loaded own profile: header, stats, interests, languages and the
/// private reliability.
class OwnProfileContent extends StatelessWidget {
  const OwnProfileContent({
    required this.profile,
    this.onSettings,
    this.onEdit,
    this.refreshing = false,
    super.key,
  });

  final OwnProfile profile;
  final VoidCallback? onSettings;
  final VoidCallback? onEdit;

  /// The profile is reloading: the header leaves room for the refresh
  /// spinner under the cover.
  final bool refreshing;

  static ImageProvider? _image(
    BuildContext context,
    OwnProfileImage? image, {
    required double logicalWidth,
  }) => image == null
      ? null
      : resolveMediaImage(
          image.url,
          baseUrl: Env.api.url,
          version: image.url,
          maxWidth: mediaDecodeSize(context, logicalWidth),
        );

  Future<void> _viewAvatar(BuildContext context, OwnProfileImage image) {
    // Full size: the header's avatar is decoded small.
    final full = resolveMediaImage(image.url, baseUrl: Env.api.url);
    if (full == null) return Future<void>.value();
    return KezinImageViewer.show(
      context,
      // The title names the viewer; the photo needs no second name.
      title: profile.displayName,
      images: [KezinGalleryImage(image: full, alt: image.altText)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reputation = profile.reputation;
    final avatarImage = profile.avatar;
    final avatar = _image(context, profile.avatar, logicalWidth: 128);
    final cover = _image(
      context,
      profile.cover,
      logicalWidth: MediaQuery.sizeOf(context).width,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing16,
      children: [
        KezinProfileHeader(
          view: KezinProfileView.own,
          name: profile.displayName,
          meta: profile.metaText(l10n),
          commercialLabel: profile.isCommercial
              ? l10n.ownProfileCommercial
              : null,
          avatar: avatar,
          cover: cover,
          coverAlt: profile.cover?.altText,
          editLabel: onEdit == null ? null : l10n.ownProfileEdit,
          onEdit: onEdit,
          onSettings: onSettings,
          onAvatarTap: avatarImage == null
              ? null
              : () => _viewAvatar(context, avatarImage),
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
                reputation: reputation?.toPresentation(l10n),
              ),
              OwnProfileTags(
                title: l10n.ownProfileInterestsTitle,
                tags: profile.interests,
              ),
              OwnProfileTags(
                title: l10n.ownProfileLanguagesTitle,
                tags: [
                  for (final code in profile.languages) code.languageName(l10n),
                ],
              ),
              OwnReliabilitySection(reliability: profile.reliability),
            ],
          ),
        ),
      ],
    );
  }
}
