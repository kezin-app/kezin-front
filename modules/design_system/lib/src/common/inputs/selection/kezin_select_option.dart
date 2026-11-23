import 'package:flutter/foundation.dart';

/// One choice of `KezinSelectField`, `KezinCombobox` or `KezinMultiSelect`:
/// the canonical [value] the field reports and the [label] it shows.
@immutable
class KezinSelectOption<T extends Object> {
  const KezinSelectOption({
    required this.value,
    required this.label,
    this.description,
    this.enabled = true,
  }) : assert(label != '', 'An option needs a label');

  final T value;

  /// Shown in the list and, once chosen, in the field.
  final String label;

  /// A second line in the list.
  final String? description;

  /// False shows the option but does not let it be chosen.
  final bool enabled;

  @override
  bool operator ==(Object other) =>
      other is KezinSelectOption<T> &&
      other.value == value &&
      other.label == label &&
      other.description == description &&
      other.enabled == enabled;

  @override
  int get hashCode => Object.hash(value, label, description, enabled);
}
