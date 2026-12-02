import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/config/router/client_events_router.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_content_prohibited_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_draft_invalid_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_photo_invalid_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/organizing_restricted_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/publish_declined_failure.dart';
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

/// The event form (BRQ-04 S1, R16), opened by the `CreateEventRouteContract`
/// for a signed-in user. [ownerId] is that user: the Draft is kept per user
/// on the device. Closing returns to where ⊕ was tapped and keeps the Draft.
@RoutePage()
class EventEditorScreen extends StatelessWidget implements AutoRouteWrapper {
  const EventEditorScreen({required this.ownerId, this.placeId, super.key});

  final String ownerId;

  /// The catalog place of "Create an event here" (Story 105.2).
  final String? placeId;

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) => context.di<EventEditorBloc>(param1: ownerId)
          ..add(
            EventEditorEvent.started(
              languageCode: Localizations.localeOf(context).languageCode,
              placeId: placeId,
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
          context.router.replace(EventPageRoute(eventId: published.eventId)),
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
      context.openClientRoute(AppealRouteContract(appealCaseId: appealCaseId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<EventEditorBloc, EventEditorState>(
      listenWhen: (previous, current) =>
          previous.publishStatus != current.publishStatus,
      listener: _onPublishChanged,
      builder: (context, state) {
        final bloc = context.read<EventEditorBloc>();
        return Scaffold(
          bottomNavigationBar: state.phase == EventEditorPhase.editing
              ? KezinBottomActionBar(
                  primary: KezinBottomAction(
                    label: l10n.eventEditorPublish,
                    loading: state.publishStatus.isLoading,
                    onPressed: state.publishStatus.isLoading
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
            title: l10n.eventEditorTitle,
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
                uploads: state.uploads,
                showAllIssues: state.showAllIssues,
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
