import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_attendance/src/common/presentation/extensions/client_attendance_context_x.dart';
import 'package:client_attendance/src/features/scanner/presentation/blocs/scanner/scanner_bloc.dart';
import 'package:client_attendance/src/features/scanner/presentation/widgets/scanner_camera.dart';
import 'package:client_attendance/src/features/scanner/presentation/widgets/scanner_join_offer.dart';
import 'package:client_attendance/src/features/scanner/presentation/widgets/scanner_permission_denied.dart';
import 'package:client_attendance/src/features/scanner/presentation/widgets/scanner_result.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The in-app QR scanner of an event (BRQ-06 S1 steps 2-3), opened by
/// path from the event page: the user expects [eventId], and a code of
/// another event is refused (A6). An offline scan is queued under the id of
/// the signed-in user, read from the [CurrentUserReader] (A5); the router
/// guard keeps guests out.
@RoutePage()
class ScannerScreen extends StatelessWidget implements AutoRouteWrapper {
  const ScannerScreen({@PathParam() required this.eventId, super.key});

  final String eventId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<ScannerBloc>(
      param1: eventId,
      param2: context.read<CurrentUserReader>().userId ?? '',
    ),
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    void back() => unawaited(context.router.maybePop());
    return Scaffold(
      appBar: KezinAppBar(title: context.l10n.scannerTitle, onBack: back),
      body: BlocBuilder<ScannerBloc, ScannerState>(
        builder: (context, state) => switch (state.phase) {
          ScannerPhase.checking when state.token != null => ScannerJoinOffer(
            joining: true,
            onJoin: () {},
            onCancel: () {},
          ),
          ScannerPhase.scanning || ScannerPhase.checking => ScannerCamera(
            checking: state.phase == ScannerPhase.checking,
            onCode: (token) =>
                context.read<ScannerBloc>().add(ScannerEvent.codeRead(token)),
            permissionDeniedBuilder: (context) =>
                ScannerPermissionDenied(onBack: back),
          ),
          ScannerPhase.joinOffer => ScannerJoinOffer(
            onJoin: () => context.read<ScannerBloc>().add(
              ScannerEvent.joinConfirmed(context.read<BeforeFirstJoinGate>()),
            ),
            onCancel: () =>
                context.read<ScannerBloc>().add(const ScannerEvent.restarted()),
          ),
          ScannerPhase.done || ScannerPhase.refused => ScannerResult(
            outcome: state.outcome,
            failure: state.failure,
            onDone: back,
            onScanAgain: () =>
                context.read<ScannerBloc>().add(const ScannerEvent.restarted()),
          ),
        },
      ),
    );
  }
}
