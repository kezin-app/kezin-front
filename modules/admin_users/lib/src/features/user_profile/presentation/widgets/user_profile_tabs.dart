import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/features/user_profile/presentation/blocs/user_tab/user_tab_bloc.dart';
import 'package:admin_users/src/features/user_profile/presentation/extensions/user_profile_labels_x.dart';
import 'package:admin_users/src/features/user_profile/presentation/widgets/user_tab_panel.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The five tabs of a profile: blocks, reports, moderation history, events
/// organized and events joined (BRQ-13 S3 step 2). Each opens its own
/// `UserTabBloc` when selected, so a failing list does not touch the
/// others.
class UserProfileTabs extends StatefulWidget {
  const UserProfileTabs({
    required this.userId,
    this.canOpenCases = false,
    this.canOpenEvents = false,
    super.key,
  });

  final String userId;

  /// Whether report rows open their case.
  final bool canOpenCases;

  /// Whether event rows open the event card.
  final bool canOpenEvents;

  @override
  State<UserProfileTabs> createState() => _UserProfileTabsState();
}

class _UserProfileTabsState extends State<UserProfileTabs> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const groups = UserProfileTabGroup.values;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing16,
      children: [
        KezinTabs(
          semanticLabel: l10n.profileTabsLabel,
          layout: KezinTabsLayout.scrollable,
          tabs: [
            for (final group in groups) KezinTab(label: group.label(l10n)),
          ],
          selectedIndex: _index,
          onChanged: (index) => setState(() => _index = index),
        ),
        BlocProvider(
          key: ValueKey(_index),
          create: (_) => sl<UserTabBloc>()
            ..add(
              UserTabStartedEvent(
                userId: widget.userId,
                tab: groups[_index].first,
              ),
            ),
          child: UserTabPanel(
            group: groups[_index],
            canOpenCases: widget.canOpenCases,
            canOpenEvents: widget.canOpenEvents,
          ),
        ),
      ],
    );
  }
}
