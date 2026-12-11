import 'dart:async';

import 'package:client_events/src/common/event_view/domain/entities/event_organizer_info.dart';
import 'package:client_events/src/common/event_view/presentation/widgets/event_page_organizer.dart';
import 'package:client_events/src/common/event_view/presentation/widgets/event_page_where.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_about_block.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_banners.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_fact_rows.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_header_block.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_photos_block.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_place_block.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_block_sheet.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The editor (BRQ-04 S1, S2, S6): the event as its page will show it,
/// every block opening its own bottom sheet. In page order: the notices,
/// title with category and type, the facts, the Organizer, «О встрече», the
/// photos, then the place with the Meeting Point once a place is chosen.
///
/// When Publish or Save finds something to fix, the page scrolls to the
/// first block in error (A2).
class EventEditorView extends StatefulWidget {
  const EventEditorView({this.mapLayerBuilder, super.key});

  /// Replaces the OpenStreetMap layer in tests.
  final EventMapLayerBuilder? mapLayerBuilder;

  @override
  State<EventEditorView> createState() => _EventEditorViewState();
}

class _EventEditorViewState extends State<EventEditorView> {
  final Map<EventEditorBlock, GlobalKey> _keys = {
    for (final block in EventEditorBlock.values) block: GlobalKey(),
  };
  final GlobalKey _top = GlobalKey();

  void _open(EventEditorBlock block) =>
      unawaited(EventEditorBlockSheet.show(context, block));

  void _scrollToFirstError(EventEditorState state) {
    final first = state.blocksInError.firstOrNull;
    // The header is the first block: with it in error the page goes to the
    // top, where the banner says how many errors there are.
    final target =
        (first == null || first == EventEditorBlock.header
                ? _top
                : _keys[first])
            ?.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: KezinMotion.durationMedium,
      curve: KezinMotion.easingStandard,
    );
  }

  @override
  Widget build(BuildContext context) {
    final author = context.select<EventEditorBloc, EventOrganizerInfo?>(
      (bloc) => bloc.state.author,
    );
    return BlocListener<EventEditorBloc, EventEditorState>(
      listenWhen: (previous, current) =>
          (previous.publishStatus != current.publishStatus &&
              current.publishStatus is ErrorStateStatus) ||
          (previous.saveStatus != current.saveStatus &&
              current.saveStatus is ErrorStateStatus),
      listener: (context, state) {
        if (state.blocksInError.isNotEmpty) _scrollToFirstError(state);
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: KezinSpacing.spacing16,
          vertical: KezinSpacing.spacing24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing24,
          children: [
            EventEditorBanners(key: _top),
            EventEditorHeaderBlock(
              key: _keys[EventEditorBlock.header],
              onOpen: () => _open(EventEditorBlock.header),
            ),
            EventEditorFactRows(onOpen: _open, blockKeys: _keys),
            if (author != null) EventPageOrganizer(organizer: author),
            EventEditorAboutBlock(
              key: _keys[EventEditorBlock.about],
              onOpen: () => _open(EventEditorBlock.about),
            ),
            EventEditorPhotosBlock(
              key: _keys[EventEditorBlock.photos],
              onOpen: () => _open(EventEditorBlock.photos),
            ),
            EventEditorPlaceBlock(
              mapLayerBuilder: widget.mapLayerBuilder,
              onOpen: () => _open(EventEditorBlock.where),
            ),
          ],
        ),
      ),
    );
  }
}
