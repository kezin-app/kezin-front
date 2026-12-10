import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_attendance/src/common/presentation/extensions/client_attendance_context_x.dart';
import 'package:client_attendance/src/features/event_qr/presentation/blocs/event_qr/event_qr_bloc.dart';
import 'package:client_attendance/src/features/event_qr/presentation/widgets/event_qr_content.dart';
import 'package:client_attendance/src/features/event_qr/presentation/widgets/event_qr_load_state.dart';
import 'package:client_attendance/src/features/event_qr/presentation/widgets/periodic_refresh.dart';
import 'package:client_attendance/src/features/event_qr/presentation/widgets/raised_brightness.dart';
import 'package:core/core.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The full-screen QR code of the Organizer's event (BRQ-06 S1 steps 1 and 3,
/// R2), opened by path: the screen is bright, shows «Отмечено N из M» and
/// keeps the counter up to date while it is open.
@RoutePage()
class EventQrScreen extends StatelessWidget implements AutoRouteWrapper {
  const EventQrScreen({@PathParam() required this.eventId, super.key});

  final String eventId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<EventQrBloc>(param1: eventId)
          ..add(const EventQrEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    void back() => unawaited(context.router.maybePop());
    return RaisedBrightness(
      child: Scaffold(
        appBar: KezinAppBar(title: context.l10n.eventQrTitle, onBack: back),
        body: BlocBuilder<EventQrBloc, EventQrState>(
          builder: (context, state) {
            final view = state.view;
            if (view == null) {
              return EventQrLoadState(
                failure: switch (state.status) {
                  ErrorStateStatus(:final failure) => failure,
                  _ => null,
                },
                retrying: state.retrying,
                onRetry: () => context.read<EventQrBloc>().add(
                  const EventQrEvent.retried(),
                ),
                onBack: back,
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: PeriodicRefresh(
                    onTick: () => context.read<EventQrBloc>().add(
                      const EventQrEvent.refreshed(),
                    ),
                    child: EventQrContent(view: view),
                  ),
                ),
                KezinBottomActionBar(
                  primary: KezinBottomAction(
                    label: context.l10n.eventQrMarkManually,
                    onPressed: () => unawaited(
                      context.router.pushPath(
                        ClientAttendancePaths.checkOffOf(eventId),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
