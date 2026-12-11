import 'package:admin_moderation/src/common/config/constants/admin_moderation_navigation_paths.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The screens of the moderation section, in the order of its navigation.
enum ModerationScreen { queue, ageReviews, alerts, stopWords }

/// The page header of the four screens of the moderation section with the
/// navigation between them (BRQ-13 S1, A2, A7; BRQ-04 S5). Every staff role
/// opens all four. Screens opened from them (a case, a group, a file) have a
/// back action instead.
class ModerationSectionHeader extends StatelessWidget {
  const ModerationSectionHeader({
    required this.screen,
    required this.title,
    required this.actions,
    this.description,
    this.recordCount,
    super.key,
  });

  /// The screen shown.
  final ModerationScreen screen;
  final String title;
  final String? description;
  final int? recordCount;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KezinAdminPageHeader(
      title: title,
      description: description,
      recordCount: recordCount,
      actions: actions,
      navigation: KezinSectionNavigation(
        semanticLabel: l10n.moderationScreensLabel,
        selectedIndex: screen.index,
        links: [
          for (final item in ModerationScreen.values)
            KezinSectionLink(
              label: switch (item) {
                ModerationScreen.queue => l10n.moderationLinkQueue,
                ModerationScreen.ageReviews => l10n.queueAgeReviews,
                ModerationScreen.alerts => l10n.queueStaffAlerts,
                ModerationScreen.stopWords => l10n.queueStopWords,
              },
              onPressed: () => context.switchAdminScreen(
                switch (item) {
                  ModerationScreen.queue =>
                    AdminModerationNavigationPaths.queue,
                  ModerationScreen.ageReviews =>
                    AdminModerationNavigationPaths.ageReviews,
                  ModerationScreen.alerts =>
                    AdminModerationNavigationPaths.alerts,
                  ModerationScreen.stopWords =>
                    AdminModerationNavigationPaths.stopWords,
                },
              ),
            ),
        ],
      ),
    );
  }
}
