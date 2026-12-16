import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/common/time/almaty_wall_time.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_save_check.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_capacity_below_participants_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_content_prohibited_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_draft_invalid_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_not_editable_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_invalid_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_restriction_after_join_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/organizing_restricted_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/publish_declined_failure.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/place_hours/place_hours_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_bottom_bar.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_published_view.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_view.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The event editor (BRQ-04 S1, S2, S6, R16, R21, R22), opened by path for a
/// signed-in user: a new event, a published event to edit ([eventId]) or the
/// copy of an own event ([duplicateOf]). It looks like the event page and
/// every block opens its own sheet. The Draft of a new event is kept per
/// user on the device, under the id the [CurrentUserReader] gives. «Отмена»
/// returns to where the editor was opened and keeps the Draft.
@RoutePage()
class EventEditorScreen extends StatelessWidget implements AutoRouteWrapper {
  const EventEditorScreen({
    @queryParam this.placeId,
    @queryParam this.eventId,
    @queryParam this.duplicateOf,
    super.key,
  });

  /// The catalog place of "Create an event here".
  final String? placeId;

  /// The published event to edit (BRQ-04 S2); null creates a new one.
  final String? eventId;

  /// The own event whose copy opens as the new Draft (BRQ-04 S6).
  final String? duplicateOf;

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            context.di<EventEditorBloc>(
              param1: context.read<CurrentUserReader>().userId ?? '',
              param2: eventId,
            )..add(
              EventEditorEvent.started(
                languageCode: Localizations.localeOf(context).languageCode,
                placeId: placeId,
                duplicateOf: duplicateOf,
              ),
            ),
      ),
      BlocProvider(create: (context) => context.di<PlaceHoursBloc>()),
    ],
    child: InterfaceLanguageListener(
      onChanged: (context, languageCode) => context.read<EventEditorBloc>().add(
        EventEditorEvent.languageChanged(languageCode: languageCode),
      ),
      child: this,
    ),
  );

  static String _language(BuildContext context) =>
      Localizations.localeOf(context).languageCode;

  /// ⊕ with a Draft on the device (BRQ-04 S1.1, AC22): «Продолжить черновик»
  /// or «Новая встреча». Closing the offer closes the editor; the Draft
  /// stays.
  Future<void> _offerDraft(BuildContext context, EventDraft kept) async {
    final l10n = context.l10n;
    final bloc = context.read<EventEditorBloc>();
    final title = kept.title.trim();
    final savedAt = kept.savedAt;
    final proceed = await KezinAlert.show<bool>(
      context,
      title: l10n.eventEditorDraftOfferTitle,
      description: title.isEmpty || savedAt == null
          ? l10n.eventEditorDraftOfferHint
          : l10n.eventEditorDraftOfferSummary(
              title,
              DateFormat(
                'd MMMM, HH:mm',
                Localizations.localeOf(context).toLanguageTag(),
              ).format(almatyWallTime(savedAt)),
            ),
      primaryAction: KezinOverlayAction(
        label: l10n.eventEditorContinueDraft,
        value: true,
      ),
      secondaryAction: KezinOverlayAction(
        label: l10n.eventEditorNewEvent,
        value: false,
      ),
    );
    if (!context.mounted) return;
    switch (proceed) {
      case true:
        bloc.add(const EventEditorEvent.continued());
      case false:
        bloc.add(EventEditorEvent.restarted(languageCode: _language(context)));
      case null:
        unawaited(context.router.maybePop());
    }
  }

  /// «Черновик восстановлен» (A18) with «Начать заново», which deletes the
  /// Draft once the Organizer confirmed (4.6 Draft → Deleted).
  void _sayDraftRestored(BuildContext context) {
    final l10n = context.l10n;
    KezinSnackbar.show(
      context,
      message: l10n.eventEditorDraftRestored,
      tone: KezinSnackbarTone.info,
      actionLabel: l10n.eventEditorStartOver,
      onAction: () => unawaited(_confirmStartOver(context)),
    );
  }

  Future<void> _confirmStartOver(BuildContext context) async {
    final l10n = context.l10n;
    final bloc = context.read<EventEditorBloc>();
    final languageCode = _language(context);
    final confirmed = await KezinAlert.show<bool>(
      context,
      title: l10n.eventEditorDeleteDraftTitle,
      description: l10n.eventEditorDeleteDraftDescription,
      tone: KezinOverlayTone.error,
      primaryAction: KezinOverlayAction(
        label: l10n.eventEditorDeleteDraftConfirm,
        value: true,
        destructive: true,
      ),
      secondaryAction: KezinOverlayAction(
        label: l10n.eventEditorCancel,
        value: false,
      ),
    );
    if (confirmed ?? false) {
      bloc.add(EventEditorEvent.restarted(languageCode: languageCode));
    }
  }

  void _publish(BuildContext context) => context.read<EventEditorBloc>().add(
    EventEditorEvent.publishRequested(languageCode: _language(context)),
  );

  /// What a publication failed with (BRQ-04 S5, A2, A21, A24): the Draft is
  /// kept. Errors of the values, rule P19 and no network show on the page;
  /// anything else offers «Повторить», which never creates a second event.
  void _onPublishFailed(BuildContext context, Failure failure) {
    final l10n = context.l10n;
    switch (failure) {
      case PublishDeclinedFailure() ||
          EventDraftInvalidFailure() ||
          EventContentProhibitedFailure() ||
          NoConnectionFailure():
        break;
      case OrganizingRestrictedFailure(:final reason, :final appealCaseId):
        unawaited(_showRestricted(context, reason, appealCaseId));
      case EventPhotoInvalidFailure():
        KezinSnackbar.show(
          context,
          message: l10n.eventEditorPhotoInvalid,
          tone: KezinSnackbarTone.error,
        );
      default:
        KezinSnackbar.show(
          context,
          message: l10n.eventEditorPublishFailed,
          tone: KezinSnackbarTone.error,
          actionLabel: l10n.eventEditLoadRetry,
          onAction: () => _publish(context),
        );
    }
  }

  /// What an edit ended with (BRQ-04 S2, A9, A16): the event page reloads
  /// after a save; a refusal keeps the editor and says why.
  void _onSaveChanged(BuildContext context, EventEditorState state) {
    final l10n = context.l10n;
    switch (state.saveStatus) {
      case SuccessStateStatus():
        final saved = state.saved;
        final joined = state.review.joinedCount;
        KezinSnackbar.show(
          context,
          message: (saved?.hiddenPendingReview ?? false)
              ? l10n.eventEditorSavedHidden
              : (saved?.participantsNotified ?? false) && joined > 0
              ? l10n.eventEditorSavedNotified(joined)
              : l10n.eventEditorSaved,
          tone: KezinSnackbarTone.success,
        );
        unawaited(context.router.maybePop(true));
      case ErrorStateStatus(:final failure):
        final message = switch (failure) {
          EventDraftInvalidFailure() ||
          EventContentProhibitedFailure() ||
          NoConnectionFailure() => null,
          EventCapacityBelowParticipantsFailure(:final joinedCount?) =>
            l10n.eventEditorErrorCapacityJoined(
              EventDraftRules.capacityFloor(joinedCount),
            ),
          EventCapacityBelowParticipantsFailure() =>
            l10n.eventEditErrorCapacity,
          EventRestrictionAfterJoinFailure() => l10n.eventEditErrorRestriction,
          EventNotEditableFailure() => l10n.eventEditErrorNotEditable,
          EventPhotoInvalidFailure() => l10n.eventEditorPhotoInvalid,
          _ => l10n.eventEditorSaveFailed,
        };
        if (message != null) {
          KezinSnackbar.show(
            context,
            message: message,
            tone: KezinSnackbarTone.error,
          );
        }
      default:
        break;
    }
  }

  /// What Save must confirm first (BRQ-04 S2): an edit less than two hours
  /// before the start (A8), then a change of date, time or place (R8, AC5).
  Future<void> _confirmSave(BuildContext context, EventSaveCheck check) async {
    final l10n = context.l10n;
    final bloc = context.read<EventEditorBloc>();
    if (check.withinTwoHours) {
      final proceed = await KezinAlert.show<bool>(
        context,
        title: l10n.eventEditLateTitle,
        description: l10n.eventEditLateDescription,
        tone: KezinOverlayTone.warning,
        primaryAction: KezinOverlayAction(
          label: l10n.eventEditLateConfirm,
          value: true,
        ),
        secondaryAction: KezinOverlayAction(
          label: l10n.eventEditorCancel,
          value: false,
        ),
      );
      if (!(proceed ?? false)) {
        bloc.add(const EventEditorEvent.saveDismissed());
        return;
      }
    }
    if (check.notifiesParticipants && context.mounted) {
      final proceed = await KezinAlert.show<bool>(
        context,
        title: l10n.eventEditNoticeTitle,
        description: l10n.eventEditNoticeDescription(check.joinedCount),
        tone: KezinOverlayTone.warning,
        primaryAction: KezinOverlayAction(
          label: l10n.eventEditNoticeConfirm,
          value: true,
        ),
        secondaryAction: KezinOverlayAction(
          label: l10n.eventEditorCancel,
          value: false,
        ),
      );
      if (!(proceed ?? false)) {
        bloc.add(const EventEditorEvent.saveDismissed());
        return;
      }
    }
    bloc.add(const EventEditorEvent.saveConfirmed());
  }

  Future<void> _showRestricted(
    BuildContext context,
    String? reason,
    String? appealCaseId,
  ) async {
    final l10n = context.l10n;
    final appeal = await KezinAlert.show<bool>(
      context,
      title: l10n.eventEditorRestrictedTitle,
      description: reason ?? l10n.eventEditorRestrictedDescription,
      tone: KezinOverlayTone.error,
      primaryAction: appealCaseId == null
          ? KezinOverlayAction(
              label: l10n.eventEditorRestrictedClose,
              value: false,
            )
          : KezinOverlayAction(
              label: l10n.eventEditorRestrictedAppeal,
              value: true,
            ),
      secondaryAction: appealCaseId == null
          ? null
          : KezinOverlayAction(
              label: l10n.eventEditorRestrictedClose,
              value: false,
            ),
    );
    if ((appeal ?? false) && appealCaseId != null && context.mounted) {
      unawaited(
        context.router.pushPath(
          ClientSafetyPaths.appealOf(
            appealCaseId,
            subject: AppealSubject.moderationDecision.name,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<EventEditorBloc, EventEditorState>(
          listenWhen: (previous, current) =>
              previous.phase != current.phase &&
              current.phase == EventEditorPhase.draftOffer,
          listener: (context, state) {
            final kept = state.keptDraft;
            if (kept != null) unawaited(_offerDraft(context, kept));
          },
        ),
        BlocListener<EventEditorBloc, EventEditorState>(
          listenWhen: (previous, current) =>
              !previous.draftRestored && current.draftRestored,
          listener: (context, state) => _sayDraftRestored(context),
        ),
        BlocListener<EventEditorBloc, EventEditorState>(
          listenWhen: (previous, current) =>
              previous.publishStatus != current.publishStatus,
          listener: (context, state) {
            final status = state.publishStatus;
            if (status is ErrorStateStatus) {
              _onPublishFailed(context, status.failure);
            }
          },
        ),
        BlocListener<EventEditorBloc, EventEditorState>(
          listenWhen: (previous, current) =>
              previous.saveStatus != current.saveStatus,
          listener: _onSaveChanged,
        ),
        BlocListener<EventEditorBloc, EventEditorState>(
          listenWhen: (previous, current) =>
              previous.saveCheck != current.saveCheck &&
              current.saveCheck != null,
          listener: (context, state) {
            final check = state.saveCheck;
            if (check != null) unawaited(_confirmSave(context, check));
          },
        ),
        // The catalog place and its hours follow the place and the time of
        // the Draft (A19, A20).
        BlocListener<EventEditorBloc, EventEditorState>(
          listenWhen: (previous, current) =>
              previous.phase != current.phase ||
              previous.draft.location?.placeId !=
                  current.draft.location?.placeId ||
              previous.draft.startAt != current.draft.startAt ||
              previous.draft.endAt != current.draft.endAt,
          listener: (context, state) => context.read<PlaceHoursBloc>().add(
            PlaceHoursEvent.checked(
              placeId: state.draft.location?.placeId,
              startAt: state.draft.startAt,
              endAt: state.draft.endAt,
            ),
          ),
        ),
      ],
      child: BlocBuilder<EventEditorBloc, EventEditorState>(
        buildWhen: (previous, current) =>
            previous.phase != current.phase ||
            previous.published != current.published ||
            previous.retrying != current.retrying ||
            previous.loadFailure != current.loadFailure ||
            previous.isEdit != current.isEdit,
        builder: (context, state) {
          final bloc = context.read<EventEditorBloc>();
          final published = state.published;
          final editing =
              state.phase == EventEditorPhase.editing && published == null;
          return Scaffold(
            appBar: KezinModalAppBar(
              title: eventId == null
                  ? l10n.eventEditorTitle
                  : l10n.eventEditTitle,
              cancelLabel: l10n.eventEditorCancel,
              onCancel: () => unawaited(context.router.maybePop()),
            ),
            bottomNavigationBar: editing
                ? EventEditorBottomBar(
                    onPublish: () => _publish(context),
                    onSave: () =>
                        bloc.add(const EventEditorEvent.saveRequested()),
                  )
                : null,
            body: SafeArea(
              child: published != null
                  ? EventEditorPublishedView(
                      published: published,
                      visibility: state.draft.visibility,
                      onOpenEvent: () => unawaited(
                        context.router.replacePath(
                          ClientEventsPaths.eventPageOf(published.eventId),
                        ),
                      ),
                      onShare: () => unawaited(
                        context.router.replacePath(
                          ClientEventsPaths.privateLinkOf(published.eventId),
                        ),
                      ),
                      onHome: () => context.router.popUntilRoot(),
                    )
                  : switch (state.phase) {
                      // Nothing loads while the alert waits for an answer.
                      EventEditorPhase.draftOffer => const SizedBox.shrink(),
                      EventEditorPhase.loading => KezinAnswerPage(
                        status: KezinAnswerPageStatus.loading,
                        title: l10n.eventEditorLoadingTitle,
                        description: '',
                      ),
                      EventEditorPhase.failed => KezinAnswerPage(
                        status: KezinAnswerPageStatus.error,
                        illustration: StatusIllustration.error,
                        title: l10n.eventEditLoadErrorTitle,
                        description:
                            state.loadFailure?.messageTextOrDefault(context) ??
                            '',
                        primaryActionLabel: l10n.eventEditLoadRetry,
                        primaryActionLoading: state.retrying,
                        onPrimaryAction: () => bloc.add(
                          EventEditorEvent.started(
                            languageCode: _language(context),
                            duplicateOf: duplicateOf,
                          ),
                        ),
                      ),
                      EventEditorPhase.editing => const EventEditorView(),
                    },
            ),
          );
        },
      ),
    );
  }
}
