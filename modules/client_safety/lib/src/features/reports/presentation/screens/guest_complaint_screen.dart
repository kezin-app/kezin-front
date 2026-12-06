import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_safety/src/common/presentation/extensions/client_safety_context_x.dart';
import 'package:client_safety/src/features/reports/domain/entities/report_target.dart';
import 'package:client_safety/src/features/reports/presentation/blocs/guest_complaint/guest_complaint_bloc.dart';
import 'package:client_safety/src/features/reports/presentation/extensions/report_failure_text_x.dart';
import 'package:client_safety/src/features/reports/presentation/widgets/guest_complaint_form.dart';
import 'package:client_safety/src/features/reports/presentation/widgets/guest_complaint_sent_view.dart';
import 'package:client_safety/src/features/reports/presentation/widgets/report_form_load_state.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The complaint channel of a guest (BRQ-11 A1, AC3): the contact e-mail and
/// a complaint form, with no sign-in. The reply with the case number comes
/// by e-mail.
@RoutePage()
class GuestComplaintScreen extends StatelessWidget implements AutoRouteWrapper {
  const GuestComplaintScreen({
    @queryParam this.kind,
    @queryParam this.targetId,
    @queryParam this.subject,
    @queryParam this.authorId,
    @queryParam this.authorName,
    super.key,
  });

  /// The `name` of `ReportTargetKind`; the platform when absent or unknown.
  final String? kind;
  final String? targetId;
  final String? subject;
  final String? authorId;
  final String? authorName;

  ReportTarget get _target => ReportTarget.fromPath(
    kind: kind,
    targetId: targetId,
    subject: subject,
    authorId: authorId,
    authorName: authorName,
  );

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<GuestComplaintBloc>(param1: _target)
          ..add(const GuestComplaintEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<GuestComplaintBloc, GuestComplaintState>(
      listenWhen: (previous, current) =>
          previous.submitStatus != current.submitStatus,
      listener: (context, state) {
        final status = state.submitStatus;
        if (status is ErrorStateStatus) {
          KezinSnackbar.show(
            context,
            message: status.failure is NoConnectionFailure
                ? l10n.guestComplaintOffline
                : status.failure.reportMessage(context),
            tone: KezinSnackbarTone.error,
          );
        }
      },
      builder: (context, state) {
        final receipt = state.receipt;
        return Scaffold(
          appBar: KezinAppBar(title: l10n.guestComplaintTitle),
          body: SafeArea(
            child: receipt != null
                ? GuestComplaintSentView(
                    receipt: receipt,
                    email: state.email.trim(),
                    onDone: () => unawaited(context.router.maybePop()),
                  )
                : state.loadStatus.isSuccess
                ? GuestComplaintForm(target: _target, state: state)
                : ReportFormLoadState(
                    failure: switch (state.loadStatus) {
                      ErrorStateStatus(:final failure) => failure,
                      _ => null,
                    },
                    retrying: state.retrying,
                    onRetry: () => context.read<GuestComplaintBloc>().add(
                      const GuestComplaintEvent.started(),
                    ),
                  ),
          ),
        );
      },
    );
  }
}
