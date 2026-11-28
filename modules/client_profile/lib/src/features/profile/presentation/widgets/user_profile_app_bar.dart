import 'dart:async';

import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

class UserProfileAppBar extends StatelessWidget {
  const UserProfileAppBar({
    required this.fullName,
    super.key,
    this.onShare,
    this.onEdit,
    this.onViewAvatar,
    this.onChangeAvatar,
    this.onRemoveAvatar,
    this.email,
    this.phoneNumber,
    this.avatarUrl,
    this.avatarVersion,
    this.avatarLoading = false,
    this.avatarLoadingProgress,
  });

  final String? fullName;
  final VoidCallback? onShare;
  final VoidCallback? onEdit;
  final VoidCallback? onViewAvatar;
  final VoidCallback? onChangeAvatar;
  final VoidCallback? onRemoveAvatar;
  final String? email;
  final String? phoneNumber;
  final String? avatarUrl;

  /// Changes when a new photo is uploaded (the profile's `updatedAt`), so
  /// the cached avatar is fetched again.
  final Object? avatarVersion;
  final bool avatarLoading;
  final double? avatarLoadingProgress;

  /// The expanded header fits its content: the avatar, plus a line for the
  /// name and one for the contact when there are any, so a profile without
  /// them has no empty gap under the avatar.
  double get _expandedHeight =>
      172 +
      (fullName != null ? 32 : 0) +
      (phoneNumber != null || email != null ? 24 : 0);

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      leading: IconButton(icon: const Icon(Icons.share), onPressed: onShare),
      actions: [
        IconButton(icon: const KezinIcon(KezinIcons.pencil), onPressed: onEdit),
      ],
      expandedHeight: _expandedHeight,
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final topPadding = MediaQuery.paddingOf(context).top;
          final collapsedHeight = kToolbarHeight + topPadding;
          final isCollapsed = constraints.maxHeight <= collapsedHeight + 20;

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: isCollapsed
                ? CollapsedTitle(
                    key: const ValueKey('collapsed_name'),
                    fullName: fullName,
                  )
                : ExpandedHeader(
                    key: const ValueKey('expanded_avatar'),
                    fullName: fullName,
                    avatarUrl: avatarUrl,
                    avatarVersion: avatarVersion,
                    avatarLoading: avatarLoading,
                    avatarLoadingProgress: avatarLoadingProgress,
                    onAvatarTap: _hasAvatarActions
                        ? () => _showAvatarOptions(context)
                        : null,
                    email: email,
                    phoneNumber: phoneNumber,
                  ),
          );
        },
      ),
    );
  }

  bool get _hasAvatarActions =>
      onViewAvatar != null || onChangeAvatar != null || onRemoveAvatar != null;

  Future<void> _showAvatarOptions(BuildContext context) {
    final onViewAvatar = this.onViewAvatar;
    final onChangeAvatar = this.onChangeAvatar;
    final onRemoveAvatar = this.onRemoveAvatar;
    return KezinMenu.show(
      context,
      useRootNavigator: true,
      items: [
        if (onViewAvatar != null)
          KezinMenuItem(
            label: context.l10n.profileAvatarActionView,
            icon: KezinIcons.visibility,
            onSelected: onViewAvatar,
          ),
        if (onChangeAvatar != null)
          KezinMenuItem(
            label: context.l10n.profileAvatarActionChange,
            icon: KezinIcons.pencil,
            onSelected: onChangeAvatar,
          ),
        if (onRemoveAvatar != null)
          KezinMenuItem(
            label: context.l10n.profileAvatarActionRemove,
            icon: KezinIcons.trash,
            destructive: true,
            onSelected: onRemoveAvatar,
          ),
      ],
    );
  }
}

class CollapsedTitle extends StatelessWidget {
  const CollapsedTitle({required this.fullName, super.key});

  final String? fullName;

  @override
  Widget build(BuildContext context) {
    final fullName = this.fullName;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: fullName == null
            ? const SizedBox.shrink()
            : SizedBox(
                width: 200,
                child: Text(
                  fullName,
                  style: context.kezinText.titleLarge?.copyWith(
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
      ),
    );
  }
}

class ExpandedHeader extends StatelessWidget {
  const ExpandedHeader({
    required this.fullName,
    super.key,
    this.avatarUrl,
    this.avatarVersion,
    this.avatarLoading = false,
    this.avatarLoadingProgress,
    this.onAvatarTap,
    this.email,
    this.phoneNumber,
  });

  final String? fullName;
  final String? avatarUrl;

  /// Changes when a new photo is uploaded (the profile's `updatedAt`), so
  /// the cached avatar is fetched again.
  final Object? avatarVersion;
  final bool avatarLoading;
  final double? avatarLoadingProgress;
  final VoidCallback? onAvatarTap;
  final String? email;
  final String? phoneNumber;

  @override
  Widget build(BuildContext context) {
    final fullName = this.fullName;
    // One line under the name, like the Telegram settings: phone · e-mail.
    final contact = [?phoneNumber, ?email].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(top: 64, bottom: 16),
      child: FittedBox(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _TappableAvatar(
              onTap: onAvatarTap,
              child: KezinAvatar(
                size: KezinAvatarSize.extraLarge,
                name: fullName,
                image: resolveMediaImage(
                  avatarUrl,
                  baseUrl: Env.api.url,
                  version: avatarVersion,
                  maxWidth: mediaDecodeSize(
                    context,
                    KezinAvatarSize.extraLarge.dimension,
                  ),
                  maxHeight: mediaDecodeSize(
                    context,
                    KezinAvatarSize.extraLarge.dimension,
                  ),
                ),
                // Upload progress is shown as a ring on the loading cover.
                loading: avatarLoading,
                progress: avatarLoadingProgress,
                // The full name is shown below it; a tappable avatar is
                // named by its button.
                excludeFromSemantics: fullName != null || onAvatarTap != null,
              ),
            ),
            const SizedBox(height: KezinSpacing.spacing12),
            if (fullName != null)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(
                  fullName,
                  textAlign: TextAlign.center,
                  style: context.kezinText.headlineSmall?.copyWith(
                    overflow: TextOverflow.ellipsis,
                  ),
                  maxLines: 1,
                ),
              ),
            if (contact.isNotEmpty) ...[
              const SizedBox(height: KezinSpacing.spacing4),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(
                  contact,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.kezinText.bodyMedium?.copyWith(
                    color: context.kezinColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Makes the avatar a circular button when [onTap] is given, named
/// "Avatar actions": the avatar (80) is the 48 dp target, and the ink
/// highlight and the keyboard focus ring are drawn above it.
class _TappableAvatar extends StatefulWidget {
  const _TappableAvatar({required this.onTap, required this.child});

  final VoidCallback? onTap;
  final Widget child;

  @override
  State<_TappableAvatar> createState() => _TappableAvatarState();
}

class _TappableAvatarState extends State<_TappableAvatar> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    if (onTap == null) return widget.child;
    final showRing =
        _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return Semantics(
      button: true,
      label: context.l10n.profileAvatarActions,
      child: Stack(
        children: [
          widget.child,
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              shape: CircleBorder(
                side: showRing
                    ? context.kezinElevations.focusIndicator
                    : BorderSide.none,
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                onFocusChange: (focused) => setState(() => _focused = focused),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
