import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/config/router/client_events_router.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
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
import 'package:client_events/src/features/event_editor/presentation/extensions/event_editor_issue_texts.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_choice_view.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_form.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The event form (BRQ-04 S1, R16), opened by path for a signed-in user. The
/// Draft is kept per user on the device, under the id the [CurrentUserReader]
/// gives. Closing returns to where ⊕ was tapped and keeps the Draft.
@RoutePage()
class EventEditorScreen extends StatelessWidget implements AutoRouteWrapper {
  const EventEditorScreen({
    @queryParam this.placeId,
    @queryParam this.eventId,
    @queryParam this.duplicateOf,
    super.key,
  });

  /// The catalog place of "Create an event here" (Story 105.2).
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
    child: this,
  );

  /// Opens the picker for the Event Location or the Meeting Point and keeps
  /// the answer in the Draft (BRQ-04 S7, R6). Closing the picker changes
  /// nothing.
  Future<void> _pick(BuildContext context, {required bool meetingPoint}) async {
    final bloc = context.read<EventEditorBloc>();
    final draft = bloc.state.draft;
    final picked = await context.router.push<DraftLocation>(
      EventPlacePickerRoute(
        addressOnly: meetingPoint,
        categoryId: draft.categoryId,
        startAt: draft.startAt,
        endAt: draft.endAt,
      ),
    );
    if (picked == null) return;
    final current = bloc.state.draft;
    bloc.add(
      EventEditorEvent.changed(
        meetingPoint
            ? current.copyWith(
                meetingPoint: DraftMeetingPoint(
                  address: picked.address,
                  latitude: picked.latitude,
                  longitude: picked.longitude,
                  note: current.meetingPoint?.note ?? '',
                ),
              )
            : current.copyWith(location: picked),
      ),
    );
  }

  /// What a publication ended with (BRQ-04 S1.5, S4, S5, A2, A24): the event
  /// page replaces the form; a failure keeps the Draft and says why.
  void _onPublishChanged(BuildContext context, EventEditorState state) {
    final l10n = context.l10n;
    switch (state.publishStatus) {
      case SuccessStateStatus():
        final published = state.published;
        if (published == null) return;
        KezinSnackbar.show(
          context,
          message: published.underReview
              ? l10n.eventEditorUnderReview
              : l10n.eventEditorPublished,
          tone: KezinSnackbarTone.success,
        );
        unawaited(
          context.router.replacePath(
            ClientEventsPaths.eventPageOf(published.eventId),
          ),
        );
      case ErrorStateStatus(:final failure):
        switch (failure) {
          case PublishDeclinedFailure():
            break;
          case EventDraftInvalidFailure():
            KezinSnackbar.show(
              context,
              message: l10n.eventEditorPublishFixFields,
              tone: KezinSnackbarTone.error,
            );
          case OrganizingRestrictedFailure(:final reason, :final appealCaseId):
            unawaited(_showRestricted(context, reason, appealCaseId));
          case EventContentProhibitedFailure():
            unawaited(
              KezinAlert.show<void>(
                context,
                title: l10n.eventEditorProhibitedTitle,
                description: l10n.eventEditorProhibitedDescription,
                tone: KezinOverlayTone.error,
                primaryAction: KezinOverlayAction(
                  label: l10n.eventEditorProhibitedEdit,
                ),
              ),
            );
          case EventPhotoInvalidFailure():
            KezinSnackbar.show(
              context,
              message: l10n.eventEditorPhotoInvalid,
              tone: KezinSnackbarTone.error,
            );
          default:
            KezinSnackbar.show(
              context,
              message: failure.messageTextOrDefault(context),
              tone: KezinSnackbarTone.error,
            );
        }
      default:
        break;
    }
  }

  /// What an edit ended with (BRQ-04 S2, A9, A16): the page reloads after a
  /// save; a refusal keeps the form and says why.
  void _onSaveChanged(BuildContext context, EventEditorState state) {
    final l10n = context.l10n;
    switch (state.saveStatus) {
      case SuccessStateStatus():
        KezinSnackbar.show(
          context,
          message: (state.saved?.hiddenPendingReview ?? false)
              ? l10n.eventEditorSavedHidden
              : l10n.eventEditorSaved,
          tone: KezinSnackbarTone.success,
        );
        unawaited(context.router.maybePop(true));
      case ErrorStateStatus(:final failure):
        final message = switch (failure) {
          EventDraftInvalidFailure() => l10n.eventEditorPublishFixFields,
          EventCapacityBelowParticipantsFailure() =>
            l10n.eventEditErrorCapacity,
          EventRestrictionAfterJoinFailure() => l10n.eventEditErrorRestriction,
          EventNotEditableFailure() => l10n.eventEditErrorNotEditable,
          EventPhotoInvalidFailure() => l10n.eventEditorPhotoInvalid,
          _ => null,
        };
        if (failure is EventContentProhibitedFailure) {
          unawaited(
            KezinAlert.show<void>(
              context,
              title: l10n.eventEditorProhibitedTitle,
              description: l10n.eventEditorProhibitedDescription,
              tone: KezinOverlayTone.error,
              primaryAction: KezinOverlayAction(
                label: l10n.eventEditorProhibitedEdit,
              ),
            ),
          );
          return;
        }
        KezinSnackbar.show(
          context,
          message: message ?? failure.messageTextOrDefault(context),
          tone: KezinSnackbarTone.error,
        );
      default:
        break;
    }
  }

  /// Save: a change of date, time or place is told to the Organizer first
  /// (BRQ-04 S2.2, R8, AC5).
  Future<void> _save(BuildContext context, EventEditorState state) async {
    final bloc = context.read<EventEditorBloc>();
    final original = state.original;
    final l10n = context.l10n;
    if (original != null &&
        EventDraftRules.changesScheduleOrPlace(original, state.draft)) {
      final confirmed = await KezinAlert.show<bool>(
        context,
        title: l10n.eventEditNoticeTitle,
        description: l10n.eventEditNoticeDescription,
        primaryAction: KezinOverlayAction(
          label: l10n.eventEditNoticeConfirm,
          value: true,
        ),
        secondaryAction: KezinOverlayAction(
          label: l10n.eventEditNoticeKeep,
          value: false,
        ),
      );
      if (!(confirmed ?? false)) return;
    }
    bloc.add(const EventEditorEvent.saveRequested());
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
    final editing = eventId != null;
    return BlocConsumer<EventEditorBloc, EventEditorState>(
      listenWhen: (previous, current) =>
          previous.publishStatus != current.publishStatus ||
          previous.saveStatus != current.saveStatus,
      listener: (context, state) {
        if (editing) {
          _onSaveChanged(context, state);
        } else {
          _onPublishChanged(context, state);
        }
      },
      builder: (context, state) {
        final bloc = context.read<EventEditorBloc>();
        return Scaffold(
          bottomNavigationBar: state.phase == EventEditorPhase.editing
              ? KezinBottomActionBar(
                  primary: KezinBottomAction(
                    label: editing
                        ? l10n.eventEditorSave
                        : l10n.eventEditorPublish,
                    loading: editing
                        ? state.saveStatus.isLoading
                        : state.publishStatus.isLoading,
                    onPressed: editing
                        ? (state.saveStatus.isLoading
                              ? null
                              : () => unawaited(_save(context, state)))
                        : state.publishStatus.isLoading
                        ? null
                        : () => bloc.add(
                            EventEditorEvent.publishRequested(
                              languageCode: Localizations.localeOf(
                                context,
                              ).languageCode,
                            ),
                          ),
                  ),
                )
              : null,
          appBar: KezinAppBar(
            title: editing ? l10n.eventEditTitle : l10n.eventEditorTitle,
            showBack: false,
            actions: [
              KezinIconButton(
                icon: KezinIcons.close,
                semanticLabel: l10n.eventEditorClose,
                onPressed: () => unawaited(context.router.maybePop()),
              ),
            ],
          ),
          body: SafeArea(
            child: switch (state.phase) {
              EventEditorPhase.loading => KezinAnswerPage(
                status: KezinAnswerPageStatus.loading,
                title: l10n.eventEditorLoadingTitle,
                description: '',
              ),
              EventEditorPhase.failed => KezinAnswerPage(
                status: KezinAnswerPageStatus.error,
                title: l10n.eventEditLoadErrorTitle,
                description:
                    state.loadFailure?.messageTextOrDefault(context) ?? '',
                primaryActionLabel: l10n.eventEditLoadRetry,
                primaryActionLoading: state.retrying,
                onPrimaryAction: () => bloc.add(
                  EventEditorEvent.started(
                    languageCode: Localizations.localeOf(context).languageCode,
                  ),
                ),
              ),
              EventEditorPhase.choice => EventEditorChoiceView(
                onContinue: () => bloc.add(const EventEditorEvent.continued()),
                onNewEvent: () => bloc.add(const EventEditorEvent.restarted()),
              ),
              EventEditorPhase.editing => EventEditorForm(
                draft: state.draft,
                categories: state.categories,
                categoriesFailed: state.categoriesFailed,
                issues: EventEditorIssueTexts.of(
                  context,
                  state.draft,
                  showAll: state.showAllIssues,
                ),
                onChanged: (draft) => bloc.add(EventEditorEvent.changed(draft)),
                onPickLocation: () =>
                    unawaited(_pick(context, meetingPoint: false)),
                visibilityLocked: editing,
                uploads: state.uploads,
                onAddPhotos: () =>
                    bloc.add(const EventEditorEvent.photosRequested()),
                onDismissUpload: (id) =>
                    bloc.add(EventEditorEvent.uploadDismissed(id)),
                onPickMeetingPoint: () =>
                    unawaited(_pick(context, meetingPoint: true)),
              ),
            },
          ),
        );
      },
    );
  }
}
