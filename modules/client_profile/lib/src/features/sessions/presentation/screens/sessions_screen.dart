import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/sessions/presentation/blocs/sessions/sessions_bloc.dart';
import 'package:client_profile/src/features/sessions/presentation/widgets/session_list_item.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

@RoutePage()
class SessionsScreen extends StatelessWidget
    with UiFailureHandlerMixin
    implements AutoRouteWrapper {
  const SessionsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          context.di<SessionsBloc>()..add(const SessionsEvent.started()),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SessionsBloc, SessionsState>(
      listenWhen: (previous, current) {
        return previous.transientActionFailure == null &&
                current.transientActionFailure != null ||
            !previous.listStatus.isError &&
                current.listStatus.isError &&
                current.sessions.isNotEmpty ||
            !previous.navigateToAuthAfterRevokeAll &&
                current.navigateToAuthAfterRevokeAll;
      },
      listener: _onSessionsStateChanged,
      builder: (context, state) {
        final sessions = state.sessions.where((s) => !s.isRevoked).toList();
        final isInitialLoading =
            state.listStatus.isLoading && state.sessions.isEmpty;
        final isInitialError =
            state.listStatus is ErrorStateStatus && state.sessions.isEmpty;

        return Scaffold(
          appBar: AppBar(title: Text(context.l10n.sessionsTitle)),
          body: RefreshIndicator.adaptive(
            onRefresh: () => _refresh(context),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (isInitialLoading)
                  const SliverPadding(
                    padding: EdgeInsets.only(top: KezinSpacing.spacing32),
                    sliver: SliverToBoxAdapter(
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  )
                else if (isInitialError)
                  SliverPadding(
                    padding: const EdgeInsets.all(KezinSpacing.spacing16),
                    sliver: SliverToBoxAdapter(
                      child: KezinButton(
                        type: KezinButtonType.outlined,
                        onPressed: () => context.read<SessionsBloc>().add(
                          const SessionsEvent.refreshed(),
                        ),
                        label: context.l10n.sessionsRetry,
                      ),
                    ),
                  )
                else
                  // Shared/ListView insets: 16 around, 24 between the groups; the
                  // session rows are built lazily.
                  SliverPadding(
                    padding: const EdgeInsets.all(KezinSpacing.spacing16),
                    sliver: SliverMainAxisGroup(
                      slivers: [
                        if (sessions.isEmpty)
                          SliverToBoxAdapter(
                            child: KezinListGroup(
                              children: [
                                KezinSettingsRow(
                                  title: context.l10n.sessionsListEmptyTitle,
                                  accessory: KezinSettingsAccessory.none,
                                ),
                              ],
                            ),
                          )
                        else ...[
                          KezinSliverListGroup(
                            itemCount: sessions.length,
                            itemBuilder: (context, index) {
                              final session = sessions[index];
                              return SessionListItem(
                                key: ValueKey(session.id),
                                title: _sessionTitle(session),
                                subtitle: context.l10n
                                    .sessionsSessionLastActive(
                                      DateFormat.yMMMd().add_jm().format(
                                        session.lastActive,
                                      ),
                                    ),
                                onRevoke:
                                    state.revokingAll ||
                                        state.revokingSessionId != null
                                    ? null
                                    : () => _confirmRevokeSession(
                                        context,
                                        session.id,
                                      ),
                              );
                            },
                          ),
                          const SliverToBoxAdapter(
                            child: SizedBox(height: KezinSpacing.spacing24),
                          ),
                          SliverToBoxAdapter(
                            child: KezinListGroup(
                              children: [
                                KezinListAction(
                                  title: context.l10n.revokeAllSessions,
                                  tone: KezinActionTone.destructive,
                                  onPressed: state.revokingAll
                                      ? null
                                      : () =>
                                            _confirmRevokeAllSessions(context),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _onSessionsStateChanged(
    BuildContext context,
    SessionsState state,
  ) async {
    final transient = state.transientActionFailure;
    if (transient != null) {
      final bloc = context.read<SessionsBloc>();
      await handleFailure(transient, context);
      bloc.add(const SessionsEvent.transientFailureAcknowledged());
      return;
    }

    if (state.navigateToAuthAfterRevokeAll) {
      context.read<CoreNavigationBloc>().add(
        const CoreNavigationEvent.refreshUser(),
      );
      return;
    }

    if (state.listStatus case ErrorStateStatus(:final failure)) {
      await handleFailure(failure, context);
    }
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<SessionsBloc>()
      ..add(const SessionsEvent.refreshed());
    await bloc.stream.firstWhere((state) => !state.listStatus.isLoading);
  }

  Future<void> _confirmRevokeSession(
    BuildContext context,
    String sessionId,
  ) async {
    final bloc = context.read<SessionsBloc>();
    await KezinAlert.show<void>(
      context,
      title: context.l10n.revokeSessionDialogTitle,
      description: context.l10n.revokeSessionDialogMessage,
      tone: KezinOverlayTone.error,
      primaryAction: KezinOverlayAction(
        label: context.l10n.revokeSession,
        destructive: true,
        onPressed: () =>
            bloc.add(SessionsEvent.sessionRevokeRequested(sessionId)),
      ),
      secondaryAction: KezinOverlayAction(label: context.l10n.dismiss),
    );
  }

  Future<void> _confirmRevokeAllSessions(BuildContext context) async {
    final bloc = context.read<SessionsBloc>();
    await KezinAlert.show<void>(
      context,
      title: context.l10n.revokeAllSessionsDialogTitle,
      description: context.l10n.revokeAllSessionsDialogMessage,
      tone: KezinOverlayTone.error,
      primaryAction: KezinOverlayAction(
        label: context.l10n.revokeAllSessions,
        destructive: true,
        onPressed: () => bloc.add(const SessionsEvent.revokeAllRequested()),
      ),
      secondaryAction: KezinOverlayAction(label: context.l10n.dismiss),
    );
  }

  String _sessionTitle(UserSession session) {
    final device = session.device;
    return '${device.model} - ${device.os} ${device.osVersion}';
  }
}
