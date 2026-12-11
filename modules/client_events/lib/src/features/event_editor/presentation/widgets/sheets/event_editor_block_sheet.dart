import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_hours/place_hours_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_about_sheet.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_extras_sheet.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_header_sheet.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_people_sheet.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_photos_sheet.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_when_sheet.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_where_sheet.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The bottom sheet of one block of the editor (BRQ-04 S1): one sheet per
/// block, each reading and changing the editor's Draft.
class EventEditorBlockSheet extends StatelessWidget {
  const EventEditorBlockSheet({required this.block, super.key});

  final EventEditorBlock block;

  /// Opens the sheet of [block] over the editor.
  static Future<void> show(BuildContext context, EventEditorBlock block) {
    final editor = context.read<EventEditorBloc>();
    final hours = context.read<PlaceHoursBloc>();
    return KezinBottomSheet.show<void>(
      context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: editor),
          BlocProvider.value(value: hours),
        ],
        child: EventEditorBlockSheet(block: block),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => switch (block) {
    EventEditorBlock.header => const EventEditorHeaderSheet(),
    EventEditorBlock.when => const EventEditorWhenSheet(),
    EventEditorBlock.where => const EventEditorWhereSheet(),
    EventEditorBlock.people => const EventEditorPeopleSheet(),
    EventEditorBlock.extras => const EventEditorExtrasSheet(),
    EventEditorBlock.about => const EventEditorAboutSheet(),
    EventEditorBlock.photos => const EventEditorPhotosSheet(),
  };
}
