import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The bottom sheet of one block of the editor: its title, its content and
/// «Готово». «Готово» closes a block that has nothing to fix; otherwise the
/// sheet stays and its empty required values show their errors (BRQ-04 A2).
/// Every change is already in the Draft, so closing the sheet any other way
/// loses nothing.
class EventEditorSheetFrame extends StatelessWidget {
  const EventEditorSheetFrame({
    required this.block,
    required this.title,
    required this.child,
    super.key,
  });

  final EventEditorBlock block;
  final String title;
  final Widget child;

  void _done(BuildContext context) {
    final bloc = context.read<EventEditorBloc>();
    if (bloc.state.review.issuesOf(block).isEmpty) {
      Navigator.of(context).pop();
    } else {
      bloc.add(EventEditorEvent.blockChecked(block));
    }
  }

  @override
  Widget build(BuildContext context) => KezinBottomSheet<void>(
    title: title,
    showClose: false,
    primaryAction: KezinOverlayAction(
      label: context.l10n.eventEditorDone,
      closes: false,
      onPressed: () => _done(context),
    ),
    // The slot of a sheet runs edge to edge; its sides are the content's.
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: KezinSpacing.spacing16),
      child: child,
    ),
  );
}

/// A label over a group of controls of a sheet («Тип встречи», «Начало»).
class EventEditorSheetLabel extends StatelessWidget {
  const EventEditorSheetLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: context.kezinText.titleSmall?.copyWith(
      color: context.kezinColors.onSurface,
    ),
  );
}

/// A helper or an error line under a group of controls of a sheet.
class EventEditorSheetNote extends StatelessWidget {
  const EventEditorSheetNote(this.text, {this.error = false, super.key});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final scheme = context.kezinColors;
    return Text(
      text,
      style: context.kezinText.bodySmall?.copyWith(
        color: error ? scheme.error : scheme.onSurfaceVariant,
      ),
    );
  }
}
