import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/event_editor_texts.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// The control that opens the sheet of a block: an edit icon on a filled
/// block, «Добавить» on an empty one (Figma `Editor/FactRow`,
/// `Editor/Header`).
class EventEditorBlockAction extends StatelessWidget {
  const EventEditorBlockAction({
    required this.block,
    required this.filled,
    required this.onPressed,
    super.key,
  });

  final EventEditorBlock block;
  final bool filled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = editorBlockName(context, block);
    if (filled) {
      return KezinIconButton(
        icon: KezinIcons.pencil,
        type: KezinButtonType.text,
        semanticLabel: l10n.eventEditorEditBlock(name),
        onPressed: onPressed,
      );
    }
    return KezinButton(
      label: l10n.eventEditorAdd,
      type: KezinButtonType.text,
      size: KezinButtonSize.small,
      expand: false,
      semanticLabel: l10n.eventEditorAddBlock(name),
      onPressed: onPressed,
    );
  }
}

/// Makes the whole area of a block open its sheet; the block's own control
/// stays the one node assistive technology acts on.
class EventEditorBlockTap extends StatelessWidget {
  const EventEditorBlockTap({
    required this.onTap,
    required this.child,
    super.key,
  });

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: onTap,
    child: child,
  );
}
