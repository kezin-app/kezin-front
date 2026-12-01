import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/extensions/event_editor_issue_texts.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_choice_view.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_form.dart';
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
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) => context.di<EventEditorBloc>(param1: ownerId)
      ..add(
        EventEditorEvent.started(
          languageCode: Localizations.localeOf(context).languageCode,
        ),
      ),
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<EventEditorBloc, EventEditorState>(
      builder: (context, state) {
        final bloc = context.read<EventEditorBloc>();
        return Scaffold(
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
              ),
            },
          ),
        );
      },
    );
  }
}
