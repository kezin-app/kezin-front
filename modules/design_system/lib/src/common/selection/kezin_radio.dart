import 'package:design_system/src/common/inputs/kezin_field_availability.dart';
import 'package:design_system/src/common/selection/internal/kezin_radio_indicator.dart';
import 'package:design_system/src/common/selection/internal/kezin_radio_scope.dart';
import 'package:design_system/src/common/selection/internal/kezin_selection_control.dart';
import 'package:design_system/src/foundation/extensions/build_context_kezin_x.dart';
import 'package:design_system/src/foundation/tokens/kezin_shape.dart';
import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Radio`: one choice of a mutually exclusive group. It must sit
/// below a `KezinRadioGroup<T>` of the same type, which holds the selected
/// value, the keyboard navigation and the group's one Tab stop.
///
/// The radio is selected while [value] equals the group value. A tap,
/// Space or Enter on an unselected radio selects it; a selected radio does
/// not unselect. With a [label] the row fills its parent and is the tap
/// target; without one the control is 48 × 48 and [semanticLabel] names it.
class KezinRadio<T> extends StatefulWidget {
  const KezinRadio({
    required this.value,
    this.availability = KezinFieldAvailability.enabled,
    this.label,
    this.description,
    this.semanticLabel,
    super.key,
  }) : assert(
         (label ?? semanticLabel ?? '') != '',
         'A radio needs a label or a semanticLabel',
       ),
       assert(
         description == null || label != null,
         'A description needs a label',
       );

  /// The value this radio stands for.
  final T value;

  /// Figma `Availability`.
  final KezinFieldAvailability availability;

  /// Figma `Label`; null hides the `Label Block`.
  final String? label;

  /// Figma `Description`; null is `Show Description=false`.
  final String? description;

  /// Accessible name when there is no [label].
  final String? semanticLabel;

  @override
  State<KezinRadio<T>> createState() => _KezinRadioState<T>();
}

class _KezinRadioState<T> extends State<KezinRadio<T>>
    implements KezinRadioMember<T> {
  @override
  final FocusNode focusNode = FocusNode(debugLabel: 'KezinRadio');

  KezinRadioScope<T>? _scope;

  @override
  T get value => widget.value;

  @override
  KezinFieldAvailability get availability => widget.availability;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = KezinRadioScope.maybeOf<T>(context);
    assert(
      scope != null,
      'KezinRadio<$T> must be placed below a KezinRadioGroup<$T>',
    );
    if (scope?.members != _scope?.members) _scope?.unregister(this);
    _scope = scope?..register(this);
  }

  @override
  void dispose() {
    _scope?.unregister(this);
    focusNode.dispose();
    super.dispose();
  }

  void _move({required bool forward}) => _scope?.move(this, forward: forward);

  @override
  Widget build(BuildContext context) {
    final scope = KezinRadioScope.maybeOf<T>(context);
    if (scope == null) {
      throw FlutterError(
        'KezinRadio<$T> must be placed below a KezinRadioGroup<$T>.',
      );
    }
    final scheme = context.kezinColors;
    final selected = widget.value == scope.groupValue;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return KezinSelectionControl(
      availability: widget.availability,
      onActivate: selected ? null : () => scope.onChanged(widget.value),
      indicator: KezinRadioIndicator(selected: selected),
      ringShape: KezinShape.shapeFull,
      // Figma `Shared/Radio` Focused variants: the ring is `On Surface`
      // around the selected (Primary) radio and `Primary` around the
      // unselected one, so the ring never matches the indicator's color.
      ringColor: selected ? scheme.onSurface : scheme.primary,
      targetSize: const Size.square(KezinSize.touchTargetMobile),
      label: widget.label,
      description: widget.description,
      semanticLabel: widget.semanticLabel,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      focusNode: focusNode,
      skipTraversal: scope.tabStop != this,
      shortcuts: {
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _move(forward: true),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _move(forward: false),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _move(forward: !rtl),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _move(forward: rtl),
      },
    );
  }
}
