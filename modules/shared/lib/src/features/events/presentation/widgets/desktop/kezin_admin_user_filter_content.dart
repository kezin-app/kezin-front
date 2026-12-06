import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_choice_chip_wrap.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_filter_options_check.dart';
import 'package:shared/src/common/presentation/widgets/kezin_filter_option.dart';

/// `Product/Desktop/Admin/UserFilterContent`: the user filter of the Web
/// Admin (admin app only), the content of `KezinDesktopFilterPanel`.
///
/// BRQ-13 S3 lists users by search (phone, display name, user ID, event ID —
/// the screen's search bar) with their status, so the content is one
/// `Shared/FilterGroup` [statusTitle] («Статус участника») with the
/// caller's [statusOptions] («Все статусы», «Активные»,
/// «Заблокированные») as `Shared/Chip/Choice`s: one is always selected and
/// the selection is announced, a repeated tap on the selected status
/// reports nothing, and the chips form a group named by [statusTitle]
/// (Figma draws full-width buttons, decision
/// F10). There is no gender or age filter and none of the other Figma
/// groups (decision F3). Ids must be unique and [selectedStatusId] one of
/// them (asserted).
class KezinAdminUserFilterContent extends StatelessWidget {
  const KezinAdminUserFilterContent({
    required this.statusTitle,
    required this.statusOptions,
    required this.selectedStatusId,
    required this.onStatusChanged,
    super.key,
  });

  final String statusTitle;
  final List<KezinFilterOption> statusOptions;
  final String selectedStatusId;
  final ValueChanged<String> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    assert(
      kezinCheckFilterOptions('Status', statusOptions, [selectedStatusId]),
      'Filter options are checked inside',
    );
    return KezinFilterGroup(
      title: statusTitle,
      content: KezinChoiceChipWrap(
        semanticLabel: statusTitle,
        options: statusOptions,
        selectedId: selectedStatusId,
        onSelected: onStatusChanged,
      ),
    );
  }
}
