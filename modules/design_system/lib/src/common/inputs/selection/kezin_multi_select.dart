import 'dart:ui' show SemanticsValidationResult;

import 'package:design_system/src/common/inputs/internal/kezin_field_root.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_style.dart';
import 'package:design_system/src/common/inputs/internal/kezin_field_supporting.dart';
import 'package:design_system/src/common/inputs/internal/kezin_options_overlay.dart';
import 'package:design_system/src/common/inputs/internal/kezin_options_panel.dart';
import 'package:design_system/src/common/inputs/internal/kezin_options_source.dart';
import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:design_system/src/common/inputs/selection/kezin_field_input_mode.dart';
import 'package:design_system/src/common/inputs/selection/kezin_select_option.dart';
import 'package:design_system/src/common/selection/kezin_assist_chip.dart';
import 'package:design_system/src/common/selection/kezin_input_chip.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/icons/kezin_icons.dart';
import 'package:design_system/src/foundation/tokens/kezin_spacing.dart';
import 'package:design_system/src/foundation/tokens/kezin_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/MultiSelect` and `Shared/MultiSelect/Picker` of page
/// `01 — Base · Shared` (anatomy of 10.11.2026, no field frame): the label
/// (`label/medium`, `On Surface Variant`), the chosen [values] as
/// `Shared/Chip/Input` chips that wrap, 8 apart, followed by the
/// `Shared/Chip/Assist` [addLabel] chip; [placeholder] (`body/medium`)
/// before it while nothing is chosen; the helper or error under them.
///
/// "Add" opens the options as checkboxes: from 840 dp in a popover under
/// the chip, below 840 in a bottom sheet titled with the label and closed
/// with [doneLabel]. Every checkbox change and every chip removal calls
/// [onChanged] with the chosen values in option order. Editable adds a
/// search bar ([searchPlaceholder]) above the checkboxes that filters
/// them ([emptyText] when nothing matches); Picker lists them all.
/// Read-only (or no [onChanged]) shows the chips without removal and
/// without "Add"; Disabled draws everything at 38 %. A value that is not
/// among [options] is kept in every change and shown as a chip labelled with
/// its `toString()` after the known ones, so it can be removed. (Combobox and
/// Select name an unknown value with their `valueLabel`; nothing more is
/// needed there.)
class KezinMultiSelect<T extends Object> extends StatefulWidget {
  const KezinMultiSelect({
    required this.label,
    required this.options,
    required this.values,
    required this.addLabel,
    required this.doneLabel,
    this.onChanged,
    this.inputMode = KezinFieldInputMode.picker,
    this.placeholder,
    this.searchPlaceholder,
    this.emptyText,
    this.helperText,
    this.errorText,
    this.successText,
    this.required = false,
    this.availability = KezinFieldAvailability.enabled,
    this.focusNode,
    this.autofocus = false,
    this.useRootNavigator = false,
    super.key,
  }) : assert(label != '', 'A multi-select needs a label'),
       assert(addLabel != '', 'The add chip needs a label'),
       assert(
         inputMode == KezinFieldInputMode.picker || searchPlaceholder != null,
         'Editable mode searches: pass a searchPlaceholder',
       ),
       assert(
         inputMode == KezinFieldInputMode.picker || emptyText != null,
         'Editable mode searches: pass an emptyText',
       );

  /// Figma `Label`.
  final String label;
  final List<KezinSelectOption<T>> options;

  /// The chosen values (Figma `Value`: empty is `Empty`).
  final List<T> values;
  final ValueChanged<List<T>>? onChanged;

  /// Label of the `Chip/Assist` that opens the list ("Добавить").
  final String addLabel;

  /// Button that closes the mobile bottom sheet ("Готово").
  final String doneLabel;

  /// Figma `Input Mode`.
  final KezinFieldInputMode inputMode;

  /// Figma `Placeholder` ("Не выбрано").
  final String? placeholder;
  final String? searchPlaceholder;
  final String? emptyText;

  /// Figma `Helper Text` and `Error Message`.
  final String? helperText;
  final String? errorText;

  /// A confirmation under the chips (helper colours; no Figma variant).
  final String? successText;
  final bool required;

  /// Figma `Availability`.
  final KezinFieldAvailability availability;

  /// Focus of the "Add" chip, the field's tab stop.
  final FocusNode? focusNode;
  final bool autofocus;
  final bool useRootNavigator;

  @override
  State<KezinMultiSelect<T>> createState() => _KezinMultiSelectState<T>();
}

class _KezinMultiSelectState<T extends Object>
    extends State<KezinMultiSelect<T>> {
  final GlobalKey _addKey = GlobalKey();
  bool _open = false;
  FocusNode? _ownFocusNode;
  late final KezinOptionsSource<T> _source = KezinOptionsSource<T>(
    _snapshot(),
  );

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  KezinOptionsSnapshot<T> _snapshot() => (
    options: widget.options,
    selected: widget.values,
    status: null,
    statusText: null,
  );

  @override
  void initState() {
    super.initState();
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _editable) _focusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _source.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  /// Whether chips can be removed and added.
  bool get _editable =>
      widget.availability.isEnabled && widget.onChanged != null;

  /// The chosen options in option order, then the values no option has.
  List<KezinSelectOption<T>> get _chosen => [
    for (final option in widget.options)
      if (widget.values.contains(option.value)) option,
    for (final value in widget.values)
      if (!widget.options.any((option) => option.value == value))
        KezinSelectOption<T>(value: value, label: value.toString()),
  ];

  void _remove(T value) => widget.onChanged?.call([
    for (final chosen in widget.values)
      if (chosen != value) chosen,
  ]);

  Future<void> _openList() async {
    final anchor = _addKey.currentContext;
    if (anchor == null) return;
    setState(() => _open = true);
    final editable = widget.inputMode == KezinFieldInputMode.editable;
    await KezinOptionsOverlay.chooseMany<T>(
      anchor,
      title: widget.label,
      source: _source,
      onChanged: (values) => widget.onChanged?.call(values),
      doneLabel: widget.doneLabel,
      searchPlaceholder: editable ? widget.searchPlaceholder : null,
      emptyText: widget.emptyText,
      useRootNavigator: widget.useRootNavigator,
    );
    if (mounted) setState(() => _open = false);
  }

  @override
  Widget build(BuildContext context) {
    _source.sync(_snapshot());
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final editable = _editable;
    final availability = widget.availability;
    final disabled = availability.isDisabled;
    final error = disabled ? null : widget.errorText;
    final success = error == null ? widget.successText : null;
    final supporting = error ?? success ?? widget.helperText;
    final chosen = _chosen;
    final placeholder = widget.placeholder;

    return KezinFieldRoot(
      children: [
        Opacity(
          opacity: disabled ? KezinState.disabledContent : 1,
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: widget.label,
            hint: supporting,
            isRequired: widget.required,
            enabled: !disabled,
            validationResult: error != null
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing8,
              children: [
                ExcludeSemantics(
                  child: Row(
                    spacing: KezinSpacing.spacing4,
                    children: [
                      Flexible(
                        child: Text(
                          widget.label,
                          style: text.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (widget.required)
                        Text(
                          '*',
                          style: text.labelMedium?.copyWith(
                            color: scheme.error,
                          ),
                        ),
                    ],
                  ),
                ),
                Wrap(
                  spacing: KezinSpacing.spacing8,
                  runSpacing: KezinSpacing.spacing8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final option in chosen)
                      KezinInputChip(
                        label: option.label,
                        enabled: !disabled,
                        onRemoved: editable
                            ? () => _remove(option.value)
                            : null,
                      ),
                    if (chosen.isEmpty && placeholder != null)
                      Text(
                        placeholder,
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    if (editable || disabled)
                      KeyedSubtree(
                        key: _addKey,
                        child: KezinAssistChip(
                          label: widget.addLabel,
                          icon: KezinIcons.add,
                          enabled: editable,
                          expanded: _open,
                          focusNode: _focusNode,
                          onPressed: _openList,
                        ),
                      ),
                  ],
                ),
                if (supporting != null)
                  KezinFieldSupporting(
                    message: supporting,
                    kind: error != null
                        ? KezinSupportingKind.error
                        : KezinSupportingKind.helper,
                    disabled: false,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
