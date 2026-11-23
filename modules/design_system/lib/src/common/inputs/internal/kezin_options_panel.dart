import 'package:design_system/src/common/inputs/internal/kezin_option_row.dart';
import 'package:design_system/src/common/inputs/internal/kezin_option_status.dart';
import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:design_system/src/common/inputs/selection/kezin_select_option.dart';
import 'package:design_system/src/common/lists/kezin_settings_row.dart';
import 'package:design_system/src/common/search/kezin_search_bar.dart';
import 'package:design_system/src/common/selection/kezin_checkbox.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// What an open list shows, kept up to date by its field while the list is
/// open (the overlay route does not rebuild with the field): the options,
/// the caller's chosen values and, for a remote search, its status.
typedef KezinOptionsSnapshot<T extends Object> = ({
  List<KezinSelectOption<T>> options,
  List<T> selected,
  KezinOptionStatusKind? status,
  String? statusText,
});

/// The list a picker row or a MultiSelect opens (Figma `Dropdown`: a
/// `Shared/Menu` Type=Selection in a popover; `Mobile/BottomSheet` with
/// the Sheet menu; for MultiSelect `Shared/Checkbox` rows). It scrolls in
/// its popover or sheet.
///
/// Single choice ([multiple] false): a tap calls [onChosen]. Multiple: a
/// checkbox per option; each change calls [onToggled] with the caller's
/// values updated — values that are not among the options are kept (first,
/// in their order), the others follow in option order. The rows always
/// show the [source]'s chosen values.
///
/// With [searchPlaceholder] a `KezinSearchBar` above the rows filters
/// them: by label (case-insensitive, contains), or, when [onQueryChanged]
/// is given, by the caller, who updates [source] (loading and error show
/// the status text). [emptyText] says that nothing matches. [sheet] uses
/// the 56 dp rows of the bottom sheet.
class KezinOptionsPanel<T extends Object> extends StatefulWidget {
  const KezinOptionsPanel({
    required this.source,
    required this.multiple,
    required this.sheet,
    this.onChosen,
    this.onToggled,
    this.onQueryChanged,
    this.searchPlaceholder,
    this.emptyText,
    super.key,
  }) : assert(
         searchPlaceholder == null || emptyText != null,
         'A searchable list needs an emptyText',
       );

  final ValueListenable<KezinOptionsSnapshot<T>> source;
  final bool multiple;
  final bool sheet;
  final ValueChanged<T>? onChosen;
  final ValueChanged<List<T>>? onToggled;
  final ValueChanged<String>? onQueryChanged;
  final String? searchPlaceholder;
  final String? emptyText;

  @override
  State<KezinOptionsPanel<T>> createState() => _KezinOptionsPanelState<T>();
}

class _KezinOptionsPanelState<T extends Object>
    extends State<KezinOptionsPanel<T>> {
  String _query = '';

  List<KezinSelectOption<T>> _visible(List<KezinSelectOption<T>> options) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty || widget.onQueryChanged != null) return options;
    return [
      for (final option in options)
        if (option.label.toLowerCase().contains(query)) option,
    ];
  }

  void _search(String query) {
    setState(() => _query = query);
    widget.onQueryChanged?.call(query);
  }

  void _toggle(KezinOptionsSnapshot<T> snapshot, T value, bool chosen) {
    final known = {for (final option in snapshot.options) option.value};
    final next = {...snapshot.selected};
    if (chosen) {
      next.add(value);
    } else {
      next.remove(value);
    }
    widget.onToggled?.call(
      List.unmodifiable([
        for (final value in snapshot.selected)
          if (!known.contains(value)) value,
        for (final option in snapshot.options)
          if (next.contains(option.value)) option.value,
      ]),
    );
  }

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<KezinOptionsSnapshot<T>>(
        valueListenable: widget.source,
        builder: (context, snapshot, _) {
          final search = widget.searchPlaceholder;
          final empty = widget.emptyText;
          final visible = _visible(snapshot.options);
          final sheet = widget.sheet;
          final selected = snapshot.selected;
          final status = snapshot.status;
          final statusText = snapshot.statusText;
          final rowPadding = EdgeInsets.symmetric(
            horizontal: sheet ? KezinSpacing.spacing16 : KezinSpacing.spacing8,
          );

          return FocusTraversalGroup(
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: sheet ? KezinSpacing.spacing0 : KezinSpacing.spacing8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: sheet ? KezinSpacing.spacing0 : KezinSpacing.spacing4,
                children: [
                  if (search != null)
                    Padding(
                      padding: EdgeInsets.only(
                        left: rowPadding.left,
                        right: rowPadding.right,
                        bottom: KezinSpacing.spacing8,
                      ),
                      child: KezinSearchBar(
                        placeholder: search,
                        loading: status == KezinOptionStatusKind.loading,
                        onChanged: _search,
                        onCleared: () => _search(''),
                      ),
                    ),
                  if (status != null && statusText != null)
                    KezinOptionStatus(kind: status, text: statusText)
                  else if (visible.isEmpty && empty != null)
                    KezinOptionStatus(
                      kind: KezinOptionStatusKind.empty,
                      text: empty,
                    )
                  else if (widget.multiple)
                    for (final option in visible)
                      Padding(
                        padding: rowPadding,
                        child: KezinCheckbox(
                          label: option.label,
                          description: option.description,
                          selection: selected.contains(option.value)
                              ? KezinCheckboxSelection.checked
                              : KezinCheckboxSelection.unchecked,
                          availability: option.enabled
                              ? KezinFieldAvailability.enabled
                              : KezinFieldAvailability.disabled,
                          onChanged: (chosen) =>
                              _toggle(snapshot, option.value, chosen),
                        ),
                      )
                  else if (sheet)
                    for (final option in visible)
                      KezinSettingsRow(
                        title: option.label,
                        description: option.description,
                        accessory: KezinSettingsAccessory.check,
                        selected: selected.contains(option.value),
                        enabled: option.enabled,
                        onTap: () => widget.onChosen?.call(option.value),
                      )
                  else
                    for (final option in visible)
                      Padding(
                        padding: rowPadding,
                        child: KezinOptionRow(
                          label: option.label,
                          description: option.description,
                          selected: selected.contains(option.value),
                          enabled: option.enabled,
                          onTap: () => widget.onChosen?.call(option.value),
                        ),
                      ),
                ],
              ),
            ),
          );
        },
      );
}
