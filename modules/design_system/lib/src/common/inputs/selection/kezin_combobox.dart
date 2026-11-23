import 'package:design_system/src/common/inputs/internal/kezin_option_status.dart';
import 'package:design_system/src/common/inputs/internal/kezin_options_overlay.dart';
import 'package:design_system/src/common/inputs/internal/kezin_options_panel.dart';
import 'package:design_system/src/common/inputs/internal/kezin_options_source.dart';
import 'package:design_system/src/common/inputs/internal/kezin_picker_row.dart';
import 'package:design_system/src/common/inputs/internal/kezin_suggest_field.dart';
import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:design_system/src/common/inputs/selection/kezin_field_input_mode.dart';
import 'package:design_system/src/common/inputs/selection/kezin_select_option.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Menu` of `Shared/Combobox` that the caller drives:
/// the state of the results for the current query.
enum KezinComboboxStatus {
  /// [KezinCombobox.options] are the results (`Menu=Results`, or
  /// `No Results` when empty).
  results,

  /// `Menu=Loading`: the spinner and the loading text.
  loading,

  /// `Menu=Error`: the failure text in `Error`.
  error,
}

/// `Shared/Combobox` (`Input Mode=Editable`) and `Shared/Combobox/Picker`
/// of page `01 — Base · Shared`: a searchable single choice.
///
/// Editable (the default): a field with the `Search` icon; focus or typing
/// opens the results under it. The caller searches: [onQueryChanged]
/// reports the text, and [options] with [status] are the results; a query
/// without results shows [emptyText], [status] loading or error shows
/// [loadingText] or [failureText]. ↑ / ↓ highlight a row (announced),
/// Enter or a tap chooses it and calls [onChanged]; the number of results
/// is announced when it changes; leaving the field restores the chosen
/// label ([valueLabel] when the value is not among the current options).
///
/// Picker: the picker row; its list (popover from 840 dp, bottom sheet
/// below) has a search bar ([searchPlaceholder]). With [onQueryChanged]
/// the caller searches as in Editable (the open list follows [options]
/// and [status]); without it the list filters [options] by label.
/// [emptyText] says that nothing matches (and lets a row without options
/// open). Read-only opens nothing.
class KezinCombobox<T extends Object> extends StatefulWidget {
  const KezinCombobox({
    required this.label,
    required this.options,
    this.value,
    this.valueLabel,
    this.onChanged,
    this.onQueryChanged,
    this.inputMode = KezinFieldInputMode.editable,
    this.status = KezinComboboxStatus.results,
    this.placeholder,
    this.searchPlaceholder,
    this.loadingText,
    this.emptyText,
    this.failureText,
    this.helperText,
    this.errorText,
    this.successText,
    this.required = false,
    this.availability = KezinFieldAvailability.enabled,
    this.focusNode,
    this.autofocus = false,
    this.useRootNavigator = false,
    this.clearable = false,
    super.key,
  }) : assert(label != '', 'A combobox needs a label'),
       assert(
         status != KezinComboboxStatus.loading || loadingText != null,
         'Loading needs a loadingText',
       ),
       assert(
         status != KezinComboboxStatus.error || failureText != null,
         'Error needs a failureText',
       ),
       assert(
         searchPlaceholder == null || emptyText != null,
         'A searchable list needs an emptyText',
       );

  /// Figma `Label`.
  final String label;
  final List<KezinSelectOption<T>> options;
  final T? value;

  /// Label of [value] when it is not among [options].
  final String? valueLabel;
  final ValueChanged<T?>? onChanged;

  /// The typed query (Editable).
  final ValueChanged<String>? onQueryChanged;

  /// Figma `Input Mode`.
  final KezinFieldInputMode inputMode;
  final KezinComboboxStatus status;

  /// Figma `Query` in Editable ("Найти категорию"), `Placeholder` in
  /// Picker ("Не выбрано").
  final String? placeholder;

  /// Placeholder of the search bar in the Picker list; null hides it.
  final String? searchPlaceholder;

  /// Figma `Loading Text`, `Empty Text`, `Error Text`.
  final String? loadingText;
  final String? emptyText;
  final String? failureText;

  /// Figma `Helper Text` and `Error Message` (`Validation=Error`).
  final String? helperText;
  final String? errorText;

  /// Figma `Validation=Success` (Editable); ignored by Picker.
  final String? successText;
  final bool required;

  /// Figma `Availability`.
  final KezinFieldAvailability availability;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool useRootNavigator;

  /// Picker: a clear button after the pill reports null.
  final bool clearable;

  @override
  State<KezinCombobox<T>> createState() => _KezinComboboxState<T>();
}

class _KezinComboboxState<T extends Object> extends State<KezinCombobox<T>> {
  bool _open = false;
  late final KezinOptionsSource<T> _source = KezinOptionsSource<T>(
    _snapshot(),
  );

  (KezinOptionStatusKind?, String?) get _status => switch (widget.status) {
    KezinComboboxStatus.results => (null, null),
    KezinComboboxStatus.loading => (
      KezinOptionStatusKind.loading,
      widget.loadingText,
    ),
    KezinComboboxStatus.error => (
      KezinOptionStatusKind.error,
      widget.failureText,
    ),
  };

  KezinOptionsSnapshot<T> _snapshot() {
    final (status, statusText) = _status;
    return (
      options: widget.options,
      selected: [?widget.value],
      status: status,
      statusText: statusText,
    );
  }

  @override
  void dispose() {
    _source.dispose();
    super.dispose();
  }

  String? get _valueLabel {
    final value = widget.value;
    if (value == null) return null;
    for (final option in widget.options) {
      if (option.value == value) return option.label;
    }
    return widget.valueLabel;
  }

  Future<void> _openList(BuildContext anchor) async {
    setState(() => _open = true);
    final chosen = await KezinOptionsOverlay.chooseOne<T>(
      anchor,
      title: widget.label,
      source: _source,
      onQueryChanged: widget.onQueryChanged,
      searchPlaceholder: widget.searchPlaceholder,
      emptyText: widget.emptyText,
      useRootNavigator: widget.useRootNavigator,
    );
    if (!mounted) return;
    setState(() => _open = false);
    if (chosen != null && chosen != widget.value) {
      widget.onChanged?.call(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    _source.sync(_snapshot());
    if (widget.inputMode == KezinFieldInputMode.picker) {
      return KezinPickerRow(
        label: widget.label,
        valueText: _valueLabel,
        placeholder: widget.placeholder,
        helperText: widget.helperText,
        errorText: widget.errorText,
        required: widget.required,
        availability: widget.availability,
        open: _open,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        onOpen:
            widget.options.isEmpty &&
                widget.emptyText == null &&
                widget.onQueryChanged == null
            ? null
            : _openList,
        onClear: widget.clearable ? () => widget.onChanged?.call(null) : null,
      );
    }
    final (status, statusText) = _status;
    return KezinSuggestField<T>(
      label: widget.label,
      options: widget.options,
      value: widget.value,
      valueLabel: widget.valueLabel,
      filterLocally: false,
      onChanged: widget.onChanged,
      onQueryChanged: widget.onQueryChanged,
      status: status,
      statusText: statusText,
      emptyText: widget.emptyText,
      placeholder: widget.placeholder,
      helperText: widget.helperText,
      errorText: widget.errorText,
      successText: widget.successText,
      required: widget.required,
      availability: widget.availability,
      leadingIcon: KezinIcons.search,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
    );
  }
}
