import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_author_action.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_lifecycle.dart';
import 'package:client_events/src/features/event_page/domain/entities/event_page_detail.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/widgets.dart';

/// The author's «Действия» (BRQ-04 S8, R15): shown only to the author of a
/// Published or Under review event (the server lists the rows in
/// `authorActions`, empty for anyone else, AC20). The sheet lists the rows
/// the app handles, in the server's order; each calls its own callback.
class EventAuthorActionsBar extends StatelessWidget {
  const EventAuthorActionsBar({
    required this.event,
    required this.onEdit,
    required this.onCancel,
    required this.onParticipants,
    this.onInviteLink,

    this.onDuplicate,
    super.key,
  });

  final EventPageDetail event;
  final VoidCallback onEdit;
  final VoidCallback onCancel;

  /// Opens the organizer's participants screen (BRQ-05 S2, S4).
  final VoidCallback onParticipants;

  /// Opens «Ссылка-приглашение» (Story 106.1); null hides the row.
  final VoidCallback? onInviteLink;

  /// Null while the app registers no opener (the row is then not shown).
  final VoidCallback? onDuplicate;

  /// Whether the author's menu is offered on [event].
  static bool isShownFor(EventPageDetail event) =>
      event.authorActions.isNotEmpty &&
      (event.state == EventLifecycle.published ||
          event.state == EventLifecycle.underReview ||
          event.state == EventLifecycle.hidden);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final inviteLink = onInviteLink;
    final rows = <(EventAuthorAction, DsIcons, String, String, VoidCallback)>[
      for (final action in event.authorActions)
        if (action == EventAuthorAction.edit)
          (
            action,
            DsIcons.pencil,
            l10n.eventActionEdit,
            l10n.eventActionEditDescription,
            onEdit,
          )
        else if (action == EventAuthorAction.duplicate && onDuplicate != null)
          (
            action,
            DsIcons.add,
            l10n.eventActionDuplicate,
            l10n.eventActionDuplicateDescription,
            onDuplicate ?? onEdit,
          )
        else if (action == EventAuthorAction.inviteLink && inviteLink != null)
          (
            action,
            DsIcons.openInNew,
            l10n.privateLinkTitle,
            l10n.eventActionInviteLinkDescription,
            inviteLink,
          ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return DecoratedBox(
      decoration: BoxDecoration(color: context.dsColors.surface),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.spacing16),
          child: Row(
            spacing: DsSpacing.spacing12,
            children: [
              Expanded(
                child: DsButton(
                  label: l10n.eventOrganizerButton,
                  type: DsButtonType.secondary,
                  onPressed: onParticipants,
                ),
              ),
              Expanded(
                child: DsButton(
                  label: l10n.eventActionsButton,
                  type: DsButtonType.secondary,
                  onPressed: () => DsBottomSheet.show<void>(
                    context,
                    useRootNavigator: true,
                    builder: (sheetContext) => DsBottomSheet<void>(
                      title: l10n.eventActionsTitle,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final (
                                action,
                                icon,
                                label,
                                description,
                                callback,
                              )
                              in rows)
                            DsSettingsRow(
                              key: ValueKey(action),
                              title: label,
                              description: description,
                              leadingIcon: icon,
                              onTap: () {
                                Navigator.of(sheetContext).pop();
                                callback();
                              },
                            ),
                          if (event.authorActions.contains(
                            EventAuthorAction.cancel,
                          )) ...[
                            const DsDivider(),
                            DsSettingsRow(
                              title: l10n.eventCancelAction,
                              description: l10n.eventCancelActionDescription,
                              leadingIcon: DsIcons.close,
                              accessory: DsSettingsAccessory.none,
                              tone: DsActionTone.destructive,
                              onTap: () {
                                Navigator.of(sheetContext).pop();
                                onCancel();
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
