import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_formatter.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_profile_tab.dart';
import 'package:admin_users/src/features/user_profile/domain/entities/user_tab_row.dart';
import 'package:admin_users/src/features/user_profile/presentation/blocs/user_tab/user_tab_bloc.dart';
import 'package:admin_users/src/features/user_profile/presentation/extensions/user_profile_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';

/// One tab of a profile with its own loading, empty and error state; a
/// `403` shows the role state (NFR-08). Blocks and reports offer the
/// direction (by or against) as choice chips. A report row opens its case and
/// an event row the event card, when the role may open them; other rows are
/// plain (BRQ-13 S3 step 2).
class UserTabPanel extends StatelessWidget {
  const UserTabPanel({
    required this.group,
    this.canOpenCases = false,
    this.canOpenEvents = false,
    super.key,
  });

  final UserProfileTabGroup group;
  final bool canOpenCases;
  final bool canOpenEvents;

  /// Whether the rows of [tab] lead anywhere for this role.
  bool _opens(UserProfileTab? tab) => switch (tab) {
    UserProfileTab.reportsBy || UserProfileTab.reportsAgainst => canOpenCases,
    UserProfileTab.eventsOrganized ||
    UserProfileTab.eventsJoined => canOpenEvents,
    UserProfileTab.blocksBy ||
    UserProfileTab.blocksAgainst ||
    UserProfileTab.moderationHistory ||
    null => false,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<UserTabBloc>();
    final format = AdminUsersFormatter(l10n);
    return BlocBuilder<UserTabBloc, UserTabState>(
      builder: (context, state) {
        final failure = state.rows.isEmpty ? state.failure : null;
        final forbidden = failure?.isForbidden ?? false;
        final offline = failure is NoConnectionFailure;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing16,
          children: [
            if (group.tabs.length > 1)
              Wrap(
                spacing: KezinSpacing.spacing8,
                children: [
                  for (final tab in group.tabs)
                    KezinChoiceChip(
                      label: tab.directionLabel(l10n) ?? '',
                      selected: tab == state.tab,
                      onSelected: () => bloc.add(UserTabChangedEvent(tab)),
                    ),
                ],
              ),
            KezinTable<UserTabRow>(
              rows: state.rows,
              onRowTap: _opens(state.tab)
                  ? (row) {
                      if (row.caseId case final caseId?) {
                        context.openAdminPath(
                          AdminModerationPaths.caseOf(caseId),
                        );
                      } else if (row.eventId case final eventId?) {
                        context.openAdminPath(
                          AdminEventsPaths.eventOf(eventId),
                        );
                      }
                    }
                  : null,
              loading: state.status.isInitial || state.status.isLoading,
              empty: KezinTableMessage(
                title: l10n.profileTabEmptyTitle,
                description: l10n.profileTabEmptyDescription,
              ),
              error: failure == null
                  ? null
                  : KezinTableMessage(
                      title: forbidden
                          ? l10n.profileTabForbiddenTitle
                          : offline
                          ? l10n.profileOfflineTitle
                          : l10n.profileTabErrorTitle,
                      description: forbidden
                          ? l10n.profileTabForbiddenDescription
                          : offline
                          ? l10n.profileOfflineDescription
                          : l10n.profileTabErrorDescription,
                      actionLabel: forbidden ? null : l10n.profileRetry,
                      onAction: forbidden
                          ? null
                          : () => bloc.add(const UserTabRefreshedEvent()),
                    ),
              pagination: state.totalPages <= 1
                  ? null
                  : KezinDesktopPagination(
                      currentIndex: (state.page - 1).clamp(
                        0,
                        state.totalPages - 1,
                      ),
                      pageCount: state.totalPages,
                      rangeLabel: l10n.usersPagination(
                        state.page,
                        state.totalPages,
                      ),
                      onChanged: (index) =>
                          bloc.add(UserTabPageChangedEvent(index + 1)),
                    ),
              columns: [
                KezinTableColumn(
                  label: l10n.profileColumnItem,
                  width: 240,
                  flex: 2,
                  cellBuilder: (context, row) => KezinTableCell.text(
                    state.tab == UserProfileTab.moderationHistory
                        ? row.title.valueLabel(l10n)
                        : row.title,
                  ),
                ),
                KezinTableColumn(
                  label: l10n.profileColumnDetails,
                  width: 240,
                  flex: 2,
                  cellBuilder: (context, row) =>
                      KezinTableCell.text(row.subtitle ?? '-'),
                ),
                KezinTableColumn(
                  label: l10n.profileColumnStatus,
                  width: 160,
                  cellBuilder: (context, row) => KezinTableCell.text(
                    row.status?.valueLabel(l10n) ?? '-',
                  ),
                ),
                KezinTableColumn(
                  label: l10n.profileColumnDate,
                  cellBuilder: (context, row) => KezinTableCell.date(
                    format.dateTime(row.at),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
