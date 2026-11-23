import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:flutter/widgets.dart';

/// What a `KezinRadio` exposes to its `KezinRadioGroup`.
abstract interface class KezinRadioMember<T> {
  T get value;
  KezinFieldAvailability get availability;
  FocusNode get focusNode;
  BuildContext get context;
}

/// Shares the state of a `KezinRadioGroup` with its radios: the selected
/// value, the change callback and the registered radios.
class KezinRadioScope<T> extends InheritedWidget {
  const KezinRadioScope({
    required this.groupValue,
    required this.onChanged,
    required this.members,
    required this.onMembersChanged,
    required this.revision,
    required super.child,
    super.key,
  });

  final T? groupValue;
  final ValueChanged<T> onChanged;

  /// Owned by the group state; the same list across rebuilds.
  final List<KezinRadioMember<T>> members;

  /// Lets the group refresh the Tab stop once radios join or leave.
  final VoidCallback onMembersChanged;

  /// Bumped by the group after radios joined or left.
  final int revision;

  static KezinRadioScope<T>? maybeOf<T>(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KezinRadioScope<T>>();

  void register(KezinRadioMember<T> member) {
    if (members.contains(member)) return;
    members.add(member);
    onMembersChanged();
  }

  void unregister(KezinRadioMember<T> member) {
    if (members.remove(member)) onMembersChanged();
  }

  /// The radios in reading order: by position once laid out, otherwise in
  /// registration (tree) order.
  List<KezinRadioMember<T>> get ordered => orderOf(members);

  /// [members] in reading order: by position once laid out, otherwise in
  /// registration (tree) order.
  static List<KezinRadioMember<T>> orderOf<T>(
    List<KezinRadioMember<T>> members,
  ) {
    final positions = <Offset>[];
    for (final member in members) {
      final box = member.context.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) {
        return List.of(members);
      }
      positions.add(box.localToGlobal(Offset.zero));
    }
    final rtl =
        members.isNotEmpty &&
        Directionality.of(members.first.context) == TextDirection.rtl;
    final indices = List.generate(members.length, (i) => i)
      ..sort((a, b) {
        final pa = positions[a];
        final pb = positions[b];
        final byRow = pa.dy.compareTo(pb.dy);
        if (byRow != 0) return byRow;
        return rtl ? pb.dx.compareTo(pa.dx) : pa.dx.compareTo(pb.dx);
      });
    return [for (final i in indices) members[i]];
  }

  /// The one Tab stop of the group: the selected radio while it can take
  /// focus, otherwise the first enabled radio, otherwise the first
  /// read-only one.
  KezinRadioMember<T>? get tabStop => tabStopOf(members, groupValue);

  /// The Tab stop among [members] for [groupValue]; see [tabStop].
  static KezinRadioMember<T>? tabStopOf<T>(
    List<KezinRadioMember<T>> members,
    T? groupValue,
  ) {
    for (final member in members) {
      if (member.value == groupValue && !member.availability.isDisabled) {
        return member;
      }
    }
    final order = orderOf(members);
    for (final member in order) {
      if (member.availability.isEnabled) return member;
    }
    // A group with only read-only radios still has to be reachable.
    for (final member in order) {
      if (member.availability.isReadOnly) return member;
    }
    return null;
  }

  /// Moves focus from [from] to the next ([forward]) or previous enabled
  /// radio of this group, wrapping at the ends, and selects it.
  void move(KezinRadioMember<T> from, {required bool forward}) {
    final order = ordered;
    final start = order.indexOf(from);
    if (start < 0) return;
    final step = forward ? 1 : -1;
    for (var i = 1; i < order.length; i++) {
      final target = order[(start + step * i) % order.length];
      if (!target.availability.isEnabled) continue;
      target.focusNode.requestFocus();
      if (target.value != groupValue) onChanged(target.value);
      return;
    }
  }

  @override
  bool updateShouldNotify(KezinRadioScope<T> oldWidget) =>
      groupValue != oldWidget.groupValue ||
      onChanged != oldWidget.onChanged ||
      revision != oldWidget.revision;
}
