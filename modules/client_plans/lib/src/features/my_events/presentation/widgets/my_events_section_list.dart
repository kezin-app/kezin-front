import 'package:client_plans/src/common/presentation/extensions/client_plans_context_x.dart';
import 'package:client_plans/src/common/presentation/widgets/pull_to_refresh.dart';
import 'package:client_plans/src/common/presentation/widgets/pullable_center.dart';
import 'package:client_plans/src/features/my_events/presentation/blocs/my_events_list/my_events_list_bloc.dart';
import 'package:client_plans/src/features/my_events/presentation/widgets/plan_event_tile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// One list of My events: loading, the items, the empty state with "Find an
/// event" and "Create an event" (BRQ-08 A2, AC3), the cached list under an
/// offline banner with "Retry" (A9), or an error. Needs a
/// [MyEventsListBloc] above it.
class MyEventsSectionList extends StatelessWidget {
  const MyEventsSectionList({
    required this.emptyTitle,
    required this.emptyDescription,
    required this.onFindEvent,
    required this.onCreateEvent,
    super.key,
  });

  final String emptyTitle;
  final String emptyDescription;
  final VoidCallback onFindEvent;
  final VoidCallback onCreateEvent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<MyEventsListBloc, MyEventsListState>(
      listenWhen: (previous, current) =>
          previous.refreshFailureSerial != current.refreshFailureSerial,
      listener: (context, state) => KezinSnackbar.show(
        context,
        message: state.refreshFailure is NoConnectionFailure
            ? l10n.planOfflineDescription
            : l10n.planLoadErrorTitle,
        tone: KezinSnackbarTone.error,
      ),
      builder: (context, state) {
        void retry() => context.read<MyEventsListBloc>().add(
          const MyEventsListEvent.loaded(),
        );
        final failure = state.failure;
        if (state.loading && state.items.isEmpty && failure == null) {
          return const Center(
            child: KezinProgress(type: KezinProgressType.circular),
          );
        }
        if (failure != null) {
          return Center(
            child: KezinStateView(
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
          return PullToRefresh<MyEventsListBloc, MyEventsListState>(
            reload: (bloc) => bloc.add(const MyEventsListEvent.loaded()),
            isLoading: (state) => state.loading,
            builder: (physics) => PullableCenter(
              physics: physics,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  KezinStateView(
                    illustration: StatusIllustration.empty,
                    title: emptyTitle,
                    description: emptyDescription,
                    actionLabel: l10n.planFindEvent,
                    onAction: onFindEvent,
                  ),
                  KezinButton(
                    label: l10n.planCreateEvent,
                    type: KezinButtonType.text,
                    expand: false,
                    onPressed: onCreateEvent,
                  ),
                ],
              ),
            ),
          );
        }
        return Column(
          children: [
            if (state.fromCache)
              KezinBanner(
                title: l10n.planOfflineBanner,
                tone: KezinBannerTone.warning,
                primaryActionLabel: l10n.planRetry,
                onPrimaryAction: retry,
              ),
            Expanded(
              child: PullToRefresh<MyEventsListBloc, MyEventsListState>(
                reload: (bloc) => bloc.add(const MyEventsListEvent.loaded()),
                isLoading: (state) => state.loading,
                builder: (physics) => ListView.separated(
                  physics: physics,
                  // The list runs under the floating main navigation; the
                  // inset lets its end scroll above the bar.
                  padding: const EdgeInsets.all(KezinSpacing.spacing16)
                      .copyWith(
                        bottom:
                            KezinSpacing.spacing16 +
                            MediaQuery.paddingOf(context).bottom,
                      ),
                  itemCount: state.items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: KezinSpacing.spacing16),
                  itemBuilder: (context, index) =>
                      PlanEventTile(item: state.items[index]),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
