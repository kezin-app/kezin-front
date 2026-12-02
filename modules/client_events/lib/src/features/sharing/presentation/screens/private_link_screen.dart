import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/invitations/presentation/extensions/invitation_failure_text_x.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/sharing/presentation/blocs/private_link/private_link_bloc.dart';
import 'package:client_events/src/features/sharing/presentation/widgets/private_link_view.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// «Ссылка-приглашение» (BRQ-07 S3, R11, AC14, AC15): the one place where
/// the Organizer of a Private Event creates, limits, copies, shares,
/// regenerates and revokes the link. Opened by the
/// [PrivateLinkRouteContract].
@RoutePage()
class PrivateLinkScreen extends StatelessWidget implements AutoRouteWrapper {
  const PrivateLinkScreen({required this.eventId, super.key});

  final String eventId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<PrivateLinkBloc>(param1: eventId)
          ..add(const PrivateLinkEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) =>
      BlocListener<PrivateLinkBloc, PrivateLinkState>(
        listenWhen: (previous, current) =>
            previous.failureSerial != current.failureSerial,
        listener: (context, state) {
          final failure = state.failure;
          if (failure != null) {
            KezinSnackbar.show(
              context,
              message: failure.invitationMessage(context),
            );
          }
        },
        child: Scaffold(
          appBar: KezinAppBar(
            title: context.l10n.privateLinkTitle,
            onBack: () => unawaited(context.router.maybePop()),
          ),
          body: const PrivateLinkView(),
        ),
      );
}
