import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_page/event_page_bloc.dart';
import 'package:client_events/src/features/event_page/presentation/blocs/event_save/event_save_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The Save icon of the event page (BRQ-03 S1.4, A5). It shows once the page
/// has loaded and flips at once; a failure reverts it with a Snackbar. A
/// guest's tap calls [onGuestTap] (the auth wall with the pending `save`
/// action). The author of the event does not save their own event.
/// Needs an [EventPageBloc] and an [EventSaveBloc] above it.
class EventSaveButton extends StatelessWidget {
  const EventSaveButton({required this.onGuestTap, super.key});

  final VoidCallback onGuestTap;

  /// The saved flag of the loaded page, false for a guest; null while there
  /// is no page.
  static bool? _savedOf(EventPageState state) {
    final event = state.event;
    return event == null ? null : event.viewer?.isSaved ?? false;
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<EventPageBloc, EventPageState>(
        listenWhen: (previous, current) =>
            _savedOf(previous) != _savedOf(current),
        listener: (context, state) {
          final isSaved = _savedOf(state);
          if (isSaved == null) return;
          context.read<EventSaveBloc>().add(
            EventSaveEvent.synced(isSaved: isSaved),
          );
        },
      ),
      BlocListener<EventSaveBloc, EventSaveState>(
        listenWhen: (previous, current) =>
            previous.failureSerial != current.failureSerial,
        listener: (context, state) => KezinSnackbar.show(
          context,
          // The icon was reverted: still saved means the removal failed.
          message: state.isSaved
              ? context.l10n.eventSaveFailedRemove
              : context.l10n.eventSaveFailedAdd,
        ),
      ),
    ],
    child: BlocBuilder<EventPageBloc, EventPageState>(
      builder: (context, page) {
        final event = page.event;
        if (event == null || event.isOrganizerView) {
          return const SizedBox.shrink();
        }
        return BlocBuilder<EventSaveBloc, EventSaveState>(
          builder: (context, save) {
            final isSaved = save.isSaved;
            return KezinIconButton(
              icon: isSaved ? KezinIcons.bookmarkFilled : KezinIcons.bookmark,
              type: KezinButtonType.text,
              semanticLabel: isSaved
                  ? context.l10n.eventSaveRemove
                  : context.l10n.eventSaveAdd,
              onPressed: event.isGuestView
                  ? onGuestTap
                  : () => context.read<EventSaveBloc>().add(
                      const EventSaveEvent.toggled(),
                    ),
            );
          },
        );
      },
    ),
  );
}
