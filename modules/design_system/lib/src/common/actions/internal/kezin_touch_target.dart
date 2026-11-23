import 'package:design_system/src/foundation/tokens/kezin_size.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Figma layer `Touch Target`: widens the hit area of [child] to at least
/// [minSize] around its centre without changing its layout size.
///
/// A tap that lands in the widened area is passed to [child] at the nearest
/// point inside it, so the visual box of a Small button (40 high) or a Link
/// (24 high) stays the Figma size while the target stays 48 × 48. The area
/// only reaches as far as the ancestors that are hit-tested around it.
class KezinTouchTarget extends SingleChildRenderObjectWidget {
  const KezinTouchTarget({
    required Widget super.child,
    this.minSize = const Size.square(KezinSize.touchTargetMobile),
    super.key,
  });

  final Size minSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTouchTarget(minSize);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTouchTarget).minSize = minSize;
  }
}

class _RenderTouchTarget extends RenderProxyBox {
  _RenderTouchTarget(this.minSize);

  Size minSize;

  Rect get _hitRect {
    final dx = (minSize.width - size.width).clamp(0, double.infinity) / 2;
    final dy = (minSize.height - size.height).clamp(0, double.infinity) / 2;
    return Rect.fromLTRB(-dx, -dy, size.width + dx, size.height + dy);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    // A collapsed box has nothing to forward the tap to.
    if (size.isEmpty || !_hitRect.contains(position)) return false;
    final child = this.child;
    if (child == null) return false;
    final inside = Offset(
      // `Size.contains` excludes the far edges.
      position.dx.clamp(0, size.width - precisionErrorTolerance),
      position.dy.clamp(0, size.height - precisionErrorTolerance),
    );
    final hit = result.addWithRawTransform(
      transform: null,
      position: inside,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
    if (hit) result.add(BoxHitTestEntry(this, position));
    return hit;
  }
}
