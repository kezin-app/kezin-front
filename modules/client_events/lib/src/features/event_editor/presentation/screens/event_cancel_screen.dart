import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/cancel_reason.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_cancel_reason_required_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_not_cancellable_failure.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_cancel/event_cancel_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The cancellation dialog (BRQ-04 S3, AC7), opened as a dialog route over
/// the event page: closes with `countedInReputation` (a bool) once the event
/// is cancelled, null when the Organizer kept it. Submit stays disabled
/// without a reason (and without text for "Other").
@RoutePage()
class EventCancelScreen extends StatelessWidget implements AutoRouteWrapper {
  const EventCancelScreen({@PathParam() required this.eventId, super.key});

  final String eventId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<EventCancelBloc>(param1: eventId),
    child: this,
  );

  @override
  Widget build(BuildContext context) => const Align(
    alignment: Alignment.bottomCenter,
    child: EventCancelSheet(),
  );
}

/// The body of the cancellation dialog; needs an [EventCancelBloc] above.
class EventCancelSheet extends StatefulWidget {
  const EventCancelSheet({super.key});

  @override
  State<EventCancelSheet> createState() => _EventCancelSheetState();
}

class _EventCancelSheetState extends State<EventCancelSheet> {
  CancelReason? _reason;
  String _text = '';

  bool get _valid =>
      _reason != null &&
      (_reason != CancelReason.other || _text.trim().isNotEmpty);

  String _label(BuildContext context, CancelReason reason) {
    final l10n = context.l10n;
    return switch (reason) {
      CancelReason.weatherOrForceMajeure => l10n.eventCancelReasonWeather,
      CancelReason.notEnoughParticipants => l10n.eventCancelReasonNotEnough,
      CancelReason.organizerCannotAttend => l10n.eventCancelReasonCannotAttend,
      CancelReason.venueUnavailable => l10n.eventCancelReasonVenue,
      CancelReason.other => l10n.eventCancelReasonOther,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<EventCancelBloc, EventCancelState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        final status = state.status;
        if (status is SuccessStateStatus) {
          unawaited(
            context.router.maybePop(state.result?.countedInReputation ?? true),
          );
        }
      },
      builder: (context, state) {
        final status = state.status;
        final failure = status is ErrorStateStatus ? status.failure : null;
        return KezinBottomSheet<bool>(
          type: KezinBottomSheetType.alert,
          title: l10n.eventCancelTitle,
          content: l10n.eventCancelDescription,
          tone: KezinOverlayTone.error,
          primaryAction: KezinOverlayAction<bool>(
            label: l10n.eventCancelSubmit,
            destructive: true,
            closes: false,
            enabled: _valid,
            loading: status.isLoading,
            onPressed: () => context.read<EventCancelBloc>().add(
              EventCancelEvent.submitted(
                reason: _reason ?? CancelReason.other,
                text: _text,
              ),
            ),
          ),
          // The sheet sits in a route of the module's router, not in an
          // overlay route of the design system, so closing is the router's
          // (BRQ-04 S3: keeping the event closes with null).
          secondaryAction: KezinOverlayAction(
            label: l10n.eventCancelKeep,
            closes: false,
            enabled: !status.isLoading,
            onPressed: () => unawaited(context.router.maybePop()),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: KezinSpacing.spacing12,
            children: [
              KezinRadioGroup<CancelReason>(
                groupValue: _reason,
                onChanged: (reason) => setState(() => _reason = reason),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final reason in CancelReason.values)
                      KezinRadio<CancelReason>(
                        value: reason,
                        label: _label(context, reason),
                      ),
                  ],
                ),
              ),
              if (_reason == CancelReason.other)
                KezinTextArea(
                  label: l10n.eventCancelTextLabel,
                  maxLength: 500,
                  required: true,
                  onChanged: (value) => setState(() => _text = value),
                ),
              if (failure != null)
                Text(
                  switch (failure) {
                    EventNotCancellableFailure() =>
                      l10n.eventCancelNotCancellable,
                    EventCancelReasonRequiredFailure() =>
                      l10n.eventCancelTextLabel,
                    _ => failure.messageTextOrDefault(context),
                  },
                  style: context.kezinText.bodyMedium?.copyWith(
                    color: context.kezinColors.error,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
