import 'package:flutter/foundation.dart';

/// One option of a filter group (for example «Алматы», «Бег», «Сегодня» or
/// «Заблокированные»): an [id] the screen maps back to its filter value and
/// the [label] it shows.
@immutable
class KezinFilterOption {
  const KezinFilterOption({required this.id, required this.label})
    : assert(label != '', 'A filter option needs a label');

  final String id;
  final String label;

  @override
  bool operator ==(Object other) =>
      other is KezinFilterOption && other.id == id && other.label == label;

  @override
  int get hashCode => Object.hash(id, label);
}
