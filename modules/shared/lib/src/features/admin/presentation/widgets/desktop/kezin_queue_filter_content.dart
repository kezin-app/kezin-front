import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_choice_chip_wrap.dart';
import 'package:shared/src/common/presentation/widgets/internal/kezin_filter_options_check.dart';
import 'package:shared/src/common/presentation/widgets/kezin_filter_option.dart';

/// One single-choice group of `KezinQueueFilterContent`: its [title], the
/// [options] (the caller includes "All") and the selected option's id.
@immutable
class KezinQueueFilterGroup {
  const KezinQueueFilterGroup({
    required this.title,
    required this.options,
    required this.selectedId,
    required this.onSelected,
  });

  final String title;
  final List<KezinFilterOption> options;
  final String selectedId;
  final ValueChanged<String> onSelected;
}

/// `Product/Desktop/Moderation/QueueFilterContent`: the filters of the
/// moderation queue (admin app only), the content of
/// `KezinDesktopFilterPanel` (BRQ-13 S1 step 2). Each [groups] entry (item
/// kind, case kind, severity, status, assignee) is a `KezinFilterGroup` of
/// `Shared/Chip/Choice`s where one option is always selected, and
/// [overdueOnlyLabel] is a `KezinCheckbox` below them. Ids must be unique
/// per group and the selected id one of them (asserted).
class KezinQueueFilterContent extends StatelessWidget {
  const KezinQueueFilterContent({
    required this.groups,
    required this.overdueOnlyLabel,
    required this.overdueOnly,
    required this.onOverdueOnlyChanged,
    super.key,
  });

  final List<KezinQueueFilterGroup> groups;
  final String overdueOnlyLabel;
  final bool overdueOnly;
  final ValueChanged<bool> onOverdueOnlyChanged;

  @override
  Widget build(BuildContext context) {
    assert(
      groups.every(
        (group) => kezinCheckFilterOptions(group.title, group.options, [
          group.selectedId,
        ]),
      ),
      'Filter options are checked inside',
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing24,
      children: [
        for (final group in groups)
          KezinFilterGroup(
            title: group.title,
            content: KezinChoiceChipWrap(
              semanticLabel: group.title,
              options: group.options,
              selectedId: group.selectedId,
              onSelected: group.onSelected,
            ),
          ),
        KezinCheckbox(
          selection: overdueOnly
              ? KezinCheckboxSelection.checked
              : KezinCheckboxSelection.unchecked,
          label: overdueOnlyLabel,
          onChanged: onOverdueOnlyChanged,
        ),
      ],
    );
  }
}
