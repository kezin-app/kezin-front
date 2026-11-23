import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:kezin_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/base/common/selection/selection_knobs.dart';
import 'package:kezin_widgetbook/src/base/common/selection/selection_value_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Common / Selection`: the selection controls of page
/// `01 — Base · Shared`, one use case per Figma variant (`Interaction` is
/// runtime state), with a container-width and a label-length knob on every
/// use case. Each use case starts at its variant and reacts to taps.
abstract final class SelectionFolder {
  static const String name = 'Selection';

  /// Families in the order of `component-catalog.md`.
  static const List<String> families = [
    'Checkbox',
    'Radio',
    'Switch',
    'Chip/Filter',
    'Chip/Choice',
    'Chip/Assist',
    'Chip/Input',
    'SegmentedControl',
    'FilterGroup',
  ];

  /// Figma `Selection` of `Shared/Checkbox`.
  static const Map<String, KezinCheckboxSelection> checkboxVariants = {
    'Unchecked': KezinCheckboxSelection.unchecked,
    'Checked': KezinCheckboxSelection.checked,
    'Indeterminate': KezinCheckboxSelection.indeterminate,
  };

  /// Figma `Selection` of Radio, Switch and the selectable chips.
  static const Map<String, bool> selectionVariants = {
    'Unselected': false,
    'Selected': true,
  };

  static const Map<String, bool> switchVariants = {'Off': false, 'On': true};

  /// Figma `Availability` of Assist and Input chips.
  static const Map<String, bool> availabilityVariants = {
    'Enabled': true,
    'Disabled': false,
  };

  /// Figma `Active` of `Shared/SegmentedControl`.
  static const Map<String, int> segmentedVariants = {
    'First': 0,
    'Second': 1,
    'Third': 2,
    'Fourth': 3,
    'Fifth': 4,
  };

  static WidgetbookFolder folder() => WidgetbookFolder(
    name: name,
    children: [
      _checkbox(),
      _radio(),
      _switch(),
      _filterChip(),
      _choiceChip(),
      _assistChip(),
      _inputChip(),
      _segmentedControl(),
      _filterGroup(),
    ],
  );

  static WidgetbookComponent _checkbox() => WidgetbookComponent(
    name: 'Checkbox',
    useCases: [
      for (final MapEntry(key: variant, value: selection)
          in checkboxVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final label = SelectionKnobs.controlLabel(context);
            return ActionStage(
              width: ActionKnobs.width(context),
              child: SelectionValueHost<KezinCheckboxSelection>(
                initialValue: selection,
                builder: (context, value, onChanged) => KezinCheckbox(
                  selection: value,
                  availability: SelectionKnobs.availability(context),
                  label: label,
                  description: label == null
                      ? null
                      : SelectionKnobs.descriptionOf(context),
                  semanticLabel: SelectionKnobs.semanticLabel,
                  onChanged: (checked) => onChanged(
                    checked
                        ? KezinCheckboxSelection.checked
                        : KezinCheckboxSelection.unchecked,
                  ),
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _radio() => WidgetbookComponent(
    name: 'Radio',
    useCases: [
      for (final MapEntry(key: variant, value: selected)
          in selectionVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final label = SelectionKnobs.controlLabel(context);
            final availability = SelectionKnobs.availability(context);
            final description = SelectionKnobs.descriptionOf(context);
            return ActionStage(
              width: ActionKnobs.width(context),
              child: SelectionValueHost<int?>(
                // The first radio shows the variant; the second makes the
                // group, so arrow keys and taps can be tried.
                initialValue: selected ? 0 : 1,
                builder: (context, value, onChanged) => KezinRadioGroup<int?>(
                  groupValue: value,
                  onChanged: onChanged,
                  semanticLabel: SelectionKnobs.groupTitle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < 2; i++)
                        KezinRadio<int?>(
                          value: i,
                          availability: availability,
                          label: label,
                          description: label == null ? null : description,
                          semanticLabel: SelectionKnobs.semanticLabel,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _switch() => WidgetbookComponent(
    name: 'Switch',
    useCases: [
      for (final MapEntry(key: variant, value: on) in switchVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final label = SelectionKnobs.controlLabel(context);
            return ActionStage(
              width: ActionKnobs.width(context),
              child: SelectionValueHost<bool>(
                initialValue: on,
                builder: (context, value, onChanged) => KezinSwitch(
                  selected: value,
                  availability: SelectionKnobs.availability(context),
                  label: label,
                  description: label == null
                      ? null
                      : SelectionKnobs.descriptionOf(context),
                  semanticLabel: SelectionKnobs.semanticLabel,
                  onChanged: onChanged,
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _filterChip() => WidgetbookComponent(
    name: 'Chip/Filter',
    useCases: [
      for (final MapEntry(key: variant, value: selected)
          in selectionVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final label = SelectionKnobs.chipText(
              context,
              SelectionKnobs.chipLabel,
            );
            return ActionStage(
              width: ActionKnobs.width(context),
              child: SelectionValueHost<bool>(
                initialValue: selected,
                builder: (context, value, onChanged) => KezinFilterChip(
                  label: label,
                  selected: value,
                  enabled: SelectionKnobs.enabled(context),
                  onSelected: onChanged,
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _choiceChip() => WidgetbookComponent(
    name: 'Chip/Choice',
    useCases: [
      for (final MapEntry(key: variant, value: selected)
          in selectionVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final label = SelectionKnobs.chipText(
              context,
              SelectionKnobs.chipLabel,
            );
            final enabled = SelectionKnobs.enabled(context);
            return ActionStage(
              width: ActionKnobs.width(context),
              child: SelectionValueHost<int>(
                // The first chip shows the variant; the second keeps the
                // set's one selection.
                initialValue: selected ? 0 : 1,
                builder: (context, value, onChanged) => Wrap(
                  spacing: KezinSpacing.spacing8,
                  runSpacing: KezinSpacing.spacing8,
                  children: [
                    for (var i = 0; i < 2; i++)
                      KezinChoiceChip(
                        label: i == 0 ? label : SelectionKnobs.chipLabel,
                        selected: value == i,
                        enabled: enabled,
                        onSelected: () => onChanged(i),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _assistChip() => WidgetbookComponent(
    name: 'Chip/Assist',
    useCases: [
      for (final MapEntry(key: variant, value: enabled)
          in availabilityVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: KezinAssistChip(
              label: SelectionKnobs.chipText(
                context,
                SelectionKnobs.assistLabel,
              ),
              // Widgetbook knob name. hardcoded-ui-text: allow
              icon: SelectionKnobs.flag(context, 'Hide icon')
                  ? null
                  : KezinIcons.add,
              enabled: enabled,
              onPressed: () {},
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _inputChip() => WidgetbookComponent(
    name: 'Chip/Input',
    useCases: [
      for (final MapEntry(key: variant, value: enabled)
          in availabilityVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: KezinInputChip(
              label: SelectionKnobs.chipText(
                context,
                SelectionKnobs.inputLabel,
              ),
              enabled: enabled,
              // Widgetbook knob name. hardcoded-ui-text: allow
              onRemoved: SelectionKnobs.flag(context, 'Hide remove')
                  ? null
                  : () {},
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _segmentedControl() => WidgetbookComponent(
    name: 'SegmentedControl',
    useCases: [
      for (final MapEntry(key: variant, value: active)
          in segmentedVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final count = SelectionKnobs.segmentCount(context, active + 1);
            final long = SelectionKnobs.chipText(
              context,
              SelectionKnobs.segmentLabels.first,
            );
            // Widgetbook knob name. hardcoded-ui-text: allow
            final icons = SelectionKnobs.flag(context, 'Show icons');
            final enabled = SelectionKnobs.enabled(context);
            return ActionStage(
              width: ActionKnobs.width(context),
              child: SelectionValueHost<int>(
                initialValue: active,
                builder: (context, value, onChanged) => KezinSegmentedControl(
                  segments: [
                    for (var i = 0; i < count; i++)
                      KezinSegment(
                        label: i == 0 ? long : SelectionKnobs.segmentLabels[i],
                        icon: icons ? SelectionKnobs.segmentIcons[i] : null,
                      ),
                  ],
                  selectedIndex: value < count ? value : count - 1,
                  enabled: enabled,
                  onChanged: onChanged,
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _filterGroup() => WidgetbookComponent(
    name: 'FilterGroup',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: ActionKnobs.width(context),
          child: KezinFilterGroup(
            title: SelectionKnobs.chipText(context, SelectionKnobs.groupTitle),
            // Widgetbook knob name. hardcoded-ui-text: allow
            helper: SelectionKnobs.flag(context, 'Show helper')
                ? SelectionKnobs.groupHelper
                : null,
            content: SelectionValueHost<Set<int>>(
              initialValue: const {},
              builder: (context, value, onChanged) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < SelectionKnobs.groupOptions.length; i++)
                    KezinCheckbox(
                      selection: value.contains(i)
                          ? KezinCheckboxSelection.checked
                          : KezinCheckboxSelection.unchecked,
                      label: SelectionKnobs.groupOptions[i],
                      onChanged: (checked) => onChanged(
                        checked ? {...value, i} : ({...value}..remove(i)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
