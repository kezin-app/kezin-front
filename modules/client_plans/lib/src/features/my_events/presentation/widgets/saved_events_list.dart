import 'package:client_plans/src/common/presentation/extensions/client_plans_context_x.dart';
import 'package:client_plans/src/common/presentation/widgets/pull_to_refresh.dart';
import 'package:client_plans/src/common/presentation/widgets/pullable_center.dart';
import 'package:client_plans/src/features/my_events/presentation/blocs/saved_events/saved_events_bloc.dart';
import 'package:client_plans/src/features/my_events/presentation/widgets/saved_event_tile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// The "Saved" tab of My events (Q-SAVE): loading, the saved events, the
/// empty state with "Find an event", or an error with "Retry". An unsave
/// shows a snackbar with "Undo"; a failed unsave or undo shows an error.
/// Needs a [SavedEventsBloc] above it.
class SavedEventsList extends StatelessWidget {
  const SavedEventsList({required this.onFindEvent, super.key});

  final VoidCallback onFindEvent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<SavedEventsBloc, SavedEventsState>(
          listenWhen: (previous, current) =>
              previous.removedSerial != current.removedSerial,
          listener: (context, state) => DsSnackbar.show(
            context,
            message: l10n.planSavedRemoved,
            actionLabel: l10n.planSavedUndo,
            onAction: () => context.read<SavedEventsBloc>().add(
              const SavedEventsEvent.undone(),
            ),
            showTimer: true,
          ),
        ),
        BlocListener<SavedEventsBloc, SavedEventsState>(
          listenWhen: (previous, current) =>
              previous.refreshFailureSerial != current.refreshFailureSerial,
          listener: (context, state) => DsSnackbar.show(
            context,
            message: state.refreshFailure is NoConnectionFailure
                ? l10n.planOfflineDescription
                : l10n.planLoadErrorTitle,
            tone: DsSnackbarTone.error,
          ),
        ),
        BlocListener<SavedEventsBloc, SavedEventsState>(
          listenWhen: (previous, current) =>
              previous.actionFailureSerial != current.actionFailureSerial,
          listener: (context, state) => DsSnackbar.show(
            context,
            message: state.actionFailure is NoConnectionFailure
                ? l10n.planOfflineDescription
                : l10n.planSavedUpdateFailed,
            tone: DsSnackbarTone.error,
          ),
        ),
      ],
      child: BlocBuilder<SavedEventsBloc, SavedEventsState>(
        builder: (context, state) {
          void retry() => context.read<SavedEventsBloc>().add(
            const SavedEventsEvent.loaded(),
          );
          final failure = state.failure;
          if (state.loading && state.items.isEmpty && failure == null) {
            return const Center(
              child: DsProgress(type: DsProgressType.circular),
            );
          }
          if (failure != null) {
            return Center(
              child: DsStateView(
                illustration: failure is NoConnectionFailure
                    ? StatusIllustration.offline
                    : StatusIllustration.serverError,
                title: l10n.planLoadErrorTitle,
                description: failure is NoConnectionFailure
                    ? l10n.planOfflineDescription
                    : l10n.planLoadErrorDescription,
                actionLabel: l10n.planRetry,
                onAction: retry,
                actionLoading: state.loading,
              ),
            );
          }
          if (state.items.isEmpty) {
            return PullToRefresh<SavedEventsBloc, SavedEventsState>(
              reload: (bloc) => bloc.add(const SavedEventsEvent.loaded()),
              isLoading: (state) => state.loading,
              builder: (physics) => PullableCenter(
                physics: physics,
                child: DsStateView(
                  illustration: StatusIllustration.empty,
                  title: l10n.planSavedEmptyTitle,
                  description: l10n.planSavedEmptyDescription,
                  actionLabel: l10n.planFindEvent,
                  onAction: onFindEvent,
                ),
              ),
            );
          }
          return PullToRefresh<SavedEventsBloc, SavedEventsState>(
            reload: (bloc) => bloc.add(const SavedEventsEvent.loaded()),
            isLoading: (state) => state.loading,
            builder: (physics) => ListView.separated(
              physics: physics,
              // The list runs under the floating main navigation; the inset
              // lets its end scroll above the bar.
              padding: const EdgeInsets.all(DsSpacing.spacing16).copyWith(
                bottom:
                    DsSpacing.spacing16 + MediaQuery.paddingOf(context).bottom,
              ),
              itemCount: state.items.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: DsSpacing.spacing16),
              itemBuilder: (context, index) => SavedEventTile(
                key: ValueKey(state.items[index].eventId),
                item: state.items[index],
              ),
            ),
          );
        },
      ),
    );
  }
}
