import 'package:design_system/design_system.dart';
import 'package:kezin_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:kezin_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:kezin_widgetbook/src/base/common/inputs/input_knobs.dart';
import 'package:kezin_widgetbook/src/base/common/selection/selection_value_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The sliders of `Base / Common / Inputs` (story 7b): Slider and RangeSlider
/// continuous and stepped; RangeField valid, in error (minimum above
/// maximum) and over a negative domain (signed input). Figma `Interaction`
/// is runtime; availability, label length, helper and (RangeField) the
/// caller's error message are knobs; every use case holds its value.
abstract final class SliderUseCases {
  static const List<String> families = ['Slider', 'RangeSlider', 'RangeField'];

  /// Slider and RangeSlider use cases: divisions (null is continuous).
  static const Map<String, int?> sliderVariants = {
    'Continuous': null,
    'Stepped': 10,
  };

  /// RangeField use cases: the starting value (Figma `Validation`) and
  /// the domain.
  static const Map<String, (KezinNumberRange, int, int)> fieldVariants = {
    'Default': (KezinNumberRange(start: 18, end: 35), ageMin, ageMax),
    'Error': (KezinNumberRange(start: 40, end: 18), ageMin, ageMax),
    'Negative domain': (
      KezinNumberRange(start: -5, end: 10),
      temperatureMin,
      temperatureMax,
    ),
  };

  // Catalogue sample texts (Figma samples), not app text.
  static const String valueLabel = 'Значение';
  static const String rangeLabel = 'Диапазон';
  static const String limits = 'Минимум 0 · максимум 100';
  static const String ageLabel = 'Возраст участников';
  static const String from = 'От';
  static const String to = 'До';
  static const String ageHelper = 'От 18 до 99 лет, включительно';
  static const String temperatureLabel = 'Температура, °C';
  static const String temperatureHelper = 'От −30 до 40 °C';
  static const String fieldError = 'Проверьте диапазон';

  static const double min = 0;
  static const double max = 100;
  static const int ageMin = 18;
  static const int ageMax = 99;
  static const int temperatureMin = -30;
  static const int temperatureMax = 40;

  static List<WidgetbookComponent> components() => [
    WidgetbookComponent(
      name: 'Slider',
      useCases: [
        for (final MapEntry(key: name, value: divisions)
            in sliderVariants.entries)
          WidgetbookUseCase(
            name: name,
            builder: (context) => ActionStage(
              width: ActionKnobs.width(context),
              child: _SliderUseCase(divisions: divisions),
            ),
          ),
      ],
    ),
    WidgetbookComponent(
      name: 'RangeSlider',
      useCases: [
        for (final MapEntry(key: name, value: divisions)
            in sliderVariants.entries)
          WidgetbookUseCase(
            name: name,
            builder: (context) => ActionStage(
              width: ActionKnobs.width(context),
              child: _RangeSliderUseCase(divisions: divisions),
            ),
          ),
      ],
    ),
    WidgetbookComponent(
      name: 'RangeField',
      useCases: [
        for (final MapEntry(key: name, value: (initial, min, max))
            in fieldVariants.entries)
          WidgetbookUseCase(
            name: name,
            builder: (context) => ActionStage(
              width: ActionKnobs.width(context),
              child: _RangeFieldUseCase(initial: initial, min: min, max: max),
            ),
          ),
      ],
    ),
  ];

  static String? helper(BuildContext context, String text) =>
      // Widgetbook knob name. hardcoded-ui-text: allow
      InputKnobs.flag(context, 'Show helper') ? text : null;

  static String format(double value) => '${value.round()}';
}

class _SliderUseCase extends StatelessWidget {
  const _SliderUseCase({required this.divisions});

  final int? divisions;

  @override
  Widget build(BuildContext context) => SelectionValueHost<double>(
    initialValue: SliderUseCases.max / 2,
    builder: (context, value, onChanged) => KezinSlider(
      label: InputKnobs.label(context, SliderUseCases.valueLabel),
      value: value,
      onChanged: onChanged,
      max: SliderUseCases.max,
      divisions: divisions,
      formatValue: SliderUseCases.format,
      helperText: SliderUseCases.helper(context, SliderUseCases.limits),
      availability: InputKnobs.availability(context),
    ),
  );
}

class _RangeSliderUseCase extends StatelessWidget {
  const _RangeSliderUseCase({required this.divisions});

  final int? divisions;

  @override
  Widget build(BuildContext context) => SelectionValueHost<RangeValues>(
    initialValue: const RangeValues(20, 80),
    builder: (context, values, onChanged) => KezinRangeSlider(
      label: InputKnobs.label(context, SliderUseCases.rangeLabel),
      values: values,
      onChanged: onChanged,
      max: SliderUseCases.max,
      divisions: divisions,
      formatValue: SliderUseCases.format,
      helperText: SliderUseCases.helper(context, SliderUseCases.limits),
      availability: InputKnobs.availability(context),
    ),
  );
}

class _RangeFieldUseCase extends StatelessWidget {
  const _RangeFieldUseCase({
    required this.initial,
    required this.min,
    required this.max,
  });

  final KezinNumberRange initial;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    final signed = min < 0;
    return SelectionValueHost<KezinNumberRange>(
      initialValue: initial,
      builder: (context, value, onChanged) => KezinRangeField(
        label: InputKnobs.label(
          context,
          signed ? SliderUseCases.temperatureLabel : SliderUseCases.ageLabel,
        ),
        startLabel: SliderUseCases.from,
        endLabel: SliderUseCases.to,
        min: min,
        max: max,
        value: value,
        onChanged: onChanged,
        helperText: SliderUseCases.helper(
          context,
          signed ? SliderUseCases.temperatureHelper : SliderUseCases.ageHelper,
        ),
        // Widgetbook knob name. hardcoded-ui-text: allow
        errorText: InputKnobs.flag(context, 'Caller error')
            ? SliderUseCases.fieldError
            : null,
        availability: InputKnobs.availability(context),
      ),
    );
  }
}
