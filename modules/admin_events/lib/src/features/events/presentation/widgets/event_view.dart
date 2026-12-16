import 'package:admin_events/src/common/presentation/extensions/admin_events_context_x.dart';
import 'package:admin_events/src/features/events/presentation/blocs/event/event_bloc.dart';
import 'package:admin_events/src/features/events/presentation/extensions/event_failure_text_x.dart';
import 'package:admin_events/src/features/events/presentation/widgets/event_page.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_desktop.dart';

/// The event card screen body (BRQ-13 S3): loading, the card, or one of its
/// states: a `403` shows "Not available for your role", a missing event
/// "Event not found", no network "No connection", any other failure a
/// retry. A failed reload of a shown card keeps the card and tells in a
/// snackbar.
class EventView extends StatelessWidget {
  const EventView({this.caseId, super.key});

  /// The dispute case the card is opened from, when there is one.
  final String? caseId;

  @override
  Widget build(BuildContext context) => BlocConsumer<EventBloc, EventState>(
    listenWhen: (previous, current) =>
        previous.status != current.status &&
        current.failure != null &&
        current.event != null,
    listener: (context, state) => KezinSnackbar.show(
      context,
      message: state.failure?.eventMessage(context.l10n) ?? '',
      tone: KezinSnackbarTone.error,
    ),
    builder: (context, state) {
      final l10n = context.l10n;
      final event = state.event;
      final failure = state.failure;
      if (event != null) {
        return EventPage(
          event: event,
          loadedAt: state.loadedAt ?? DateTime.now(),
          refreshing: state.status.isLoading,
          caseId: caseId,
        );
      }
      if (failure == null) {
        return Center(
          child: KezinProgress(
            type: KezinProgressType.circular,
            semanticLabel: l10n.eventLoading,
          ),
        );
      }
      if (failure.isForbidden) {
        return const Center(child: AdminNotAvailableState());
      }
      // A malformed id is refused as invalid: there is nothing to retry.
      final missing =
          failure.isEventNotFound ||
          failure.eventErrorCode == 'VALIDATION_FAILED';
      final offline = failure is NoConnectionFailure;
      return Center(
        child: KezinStateView(
          illustration: missing
              ? StatusIllustration.empty
              : offline
              ? StatusIllustration.offline
              : StatusIllustration.serverError,
          title: missing
              ? l10n.eventNotFoundTitle
              : offline
              ? l10n.eventsOfflineTitle
              : l10n.eventsErrorTitle,
          description: missing
              ? l10n.eventNotFoundDescription
              : offline
              ? l10n.eventsOfflineDescription
              : l10n.eventsErrorDescription,
          expandAction: false,
          actionLabel: missing ? l10n.eventBack : l10n.eventsRetry,
          onAction: missing
              ? () => context.router.maybePop()
              : () => context.read<EventBloc>().add(
                  const EventRefreshedEvent(),
                ),
        ),
      );
    },
  );
}
