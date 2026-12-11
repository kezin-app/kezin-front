import 'dart:async';

import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The notices over the blocks of the editor, in this order: the errors
/// after Publish (BRQ-04 A2), no network (A21), rule P19 (S5.2), the
/// mandatory review (S5.4) and the copy of an event (S6). Nothing shows
/// while none applies.
class EventEditorBanners extends StatelessWidget {
  const EventEditorBanners({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<EventEditorBloc>().state;
    final errors = state.showAllIssues ? state.shownIssueCount : 0;
    final banners = [
      if (errors > 0)
        KezinBanner(
          title: l10n.eventEditorErrorsTitle(errors),
          message: l10n.eventEditorErrorsMessage,
          tone: KezinBannerTone.error,
        ),
      if (state.offline)
        KezinBanner(
          title: l10n.eventEditorOfflineTitle,
          message: l10n.eventEditorOfflineMessage,
          tone: KezinBannerTone.offline,
          primaryActionLabel: l10n.eventEditLoadRetry,
          primaryActionLoading: state.checkingConnection,
          onPrimaryAction: () => context.read<EventEditorBloc>().add(
            EventEditorEvent.connectionRetried(
              languageCode: Localizations.localeOf(context).languageCode,
            ),
          ),
        ),
      if (state.contentProhibited)
        KezinBanner(
          title: l10n.eventEditorProhibitedTitle,
          message: l10n.eventEditorProhibitedDescription,
          tone: KezinBannerTone.error,
          primaryActionLabel: l10n.eventEditorProhibitedOpenRule,
          onPrimaryAction: () => unawaited(
            KezinAlert.show<void>(
              context,
              title: l10n.eventEditorProhibitedTitle,
              description: l10n.eventEditorRuleText,
              primaryAction: KezinOverlayAction(
                label: l10n.eventEditorRuleClose,
              ),
            ),
          ),
        ),
      if (state.review.needsModeratorReview)
        KezinBanner(
          title: l10n.eventEditorReviewTitle,
          message: l10n.eventEditorReviewMessage,
        ),
      if (state.duplicated && state.draft.startAt == null)
        KezinBanner(
          title: l10n.eventEditorDuplicatedTitle,
          message: l10n.eventEditorDuplicatedMessage,
        ),
    ];
    if (banners.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing12,
      children: banners,
    );
  }
}
