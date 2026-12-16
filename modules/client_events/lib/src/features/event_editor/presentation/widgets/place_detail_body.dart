import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/place_summary.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_detail/place_detail_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/place_detail_view.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The screen of a place in all its states: the page ([PlaceDetailView]), or
/// the loading and the error with Retry under a plain app bar. Needs a
/// [PlaceDetailBloc] above it.
class PlaceDetailBody extends StatelessWidget {
  const PlaceDetailBody({
    required this.actionLabel,
    required this.onAction,
    required this.onBack,
    required this.errorTitle,
    required this.errorDescription,
    this.footer,
    super.key,
  });

  final String actionLabel;
  final ValueChanged<PlaceSummary> onAction;
  final VoidCallback onBack;
  final String errorTitle;
  final String errorDescription;

  /// The end of the page of a loaded place, see [PlaceDetailView.footer].
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<PlaceDetailBloc, PlaceDetailState>(
      builder: (context, state) {
        final place = state.place;
        if (state.status is SuccessStateStatus && place != null) {
          return Scaffold(
            body: PlaceDetailView(
              place: place,
              actionLabel: actionLabel,
              onAction: () => onAction(place.summary),
              onBack: onBack,
              footer: footer,
            ),
          );
        }
        return Scaffold(
          appBar: KezinAppBar(
            title: l10n.eventPlaceDetailTitle,
            onBack: onBack,
          ),
          body: SafeArea(
            child: state.status is ErrorStateStatus
                ? KezinAnswerPage(
                    status: KezinAnswerPageStatus.error,
                    illustration: StatusIllustration.error,
                    title: errorTitle,
                    description: errorDescription,
                    primaryActionLabel: l10n.eventPlaceRetry,
                    primaryActionLoading: state.retrying,
                    onPrimaryAction: () => context.read<PlaceDetailBloc>().add(
                      const PlaceDetailEvent.started(),
                    ),
                  )
                : const KezinSkeleton(type: KezinSkeletonType.card),
          ),
        );
      },
    );
  }
}
