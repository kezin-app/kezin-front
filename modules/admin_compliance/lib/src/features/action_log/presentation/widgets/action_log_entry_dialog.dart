import 'dart:convert';

import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_formatter.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_labels_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/log_code_labels_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/log_object_path.dart';
import 'package:admin_compliance/src/features/action_log/domain/entities/action_log_entry.dart';
import 'package:admin_compliance/src/features/action_log/presentation/blocs/action_log_entry/action_log_entry_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The details of one action entry with its chain hash (BRQ-13 R6, AC6;
/// D-28). The dialog only reads: it has no edit or delete action, and a
/// close button is its only action.
abstract final class ActionLogEntryDialog {
  /// Completes with the path of the page the reader chose to open, if any.
  static Future<String?> show(
    BuildContext context, {
    required ActionLogEntryBloc bloc,
    required ActionLogEntry entry,
  }) {
    bloc.add(ActionLogEntryOpenedEvent(entry.entryId));
    return KezinDialog.show<String>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: ActionLogEntryDialogContent(summary: entry),
      ),
    );
  }
}

class ActionLogEntryDialogContent extends StatelessWidget {
  const ActionLogEntryDialogContent({required this.summary, super.key});

  /// The row the dialog was opened from; shown until the entry is read.
  final ActionLogEntry summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<ActionLogEntryBloc, ActionLogEntryState>(
      builder: (context, state) {
        final entry = state.entry;
        final failure = state.failure;
        return KezinDialog<String>(
          title: l10n.actionLogEntryTitle,
          description: l10n.actionLogEntryDescription,
          primaryAction: KezinOverlayAction<String>(
            label: l10n.complianceClose,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing16,
            children: [
              if (failure != null)
                KezinBanner(
                  tone: KezinBannerTone.error,
                  title: l10n.complianceErrorTitle,
                  message: failure.complianceMessage(l10n),
                )
              else if (entry == null)
                KezinProgress(semanticLabel: l10n.complianceLoading)
              else
                ActionLogEntryDetails(entry: entry),
            ],
          ),
        );
      },
    );
  }
}

/// The server's code stays beside the name: the log is filtered by it.
String _withCode(String name, String code) =>
    name == code ? code : '$name ($code)';

/// Buttons to the object and the case of the entry, where a page exists.
class _LogEntryLinks extends StatelessWidget {
  const _LogEntryLinks({required this.entry});

  final ActionLogEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final object = logObjectPath(
      entry.objectType,
      entry.objectId,
      caseId: entry.caseId,
    );
    final casePath = logCasePath(entry.objectType, entry.caseId);
    if (object == null && casePath == null) return const SizedBox.shrink();
    return Wrap(
      spacing: KezinSpacing.spacing8,
      children: [
        if (object != null)
          KezinButton(
            label: l10n.logOpenObject,
            type: KezinButtonType.outlined,
            expand: false,
            onPressed: () => Navigator.of(context).pop(object),
          ),
        if (casePath != null)
          KezinButton(
            label: l10n.logOpenCase,
            type: KezinButtonType.outlined,
            expand: false,
            onPressed: () => Navigator.of(context).pop(casePath),
          ),
      ],
    );
  }
}

/// The facts, the recorded details and the chain hash of an entry.
class ActionLogEntryDetails extends StatelessWidget {
  const ActionLogEntryDetails({required this.entry, super.key});

  final ActionLogEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ComplianceFormatter(l10n);
    final dash = l10n.complianceNone;
    final actor = entry.actor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KezinSpacing.spacing16,
      children: [
        KezinCaseFacts(
          facts: [
            KezinCaseFact(
              label: l10n.actionLogColumnTime,
              value: format.dateTime(entry.occurredAt),
            ),
            KezinCaseFact(
              label: l10n.actionLogColumnActor,
              value: actor.isEmergency
                  ? '${actor.label(l10n)} (${l10n.complianceActorEmergency})'
                  : actor.label(l10n),
            ),
            KezinCaseFact(
              label: l10n.actionLogColumnAction,
              value: _withCode(l10n.logActionName(entry.action), entry.action),
            ),
            KezinCaseFact(
              label: l10n.actionLogColumnModule,
              value: l10n.logModuleName(entry.module),
            ),
            KezinCaseFact(
              label: l10n.actionLogColumnObject,
              value: l10n.logObjectName(entry.objectType),
            ),
            KezinCaseFact(
              label: l10n.actionLogFactObjectId,
              value: entry.objectId ?? dash,
            ),
            KezinCaseFact(
              label: l10n.actionLogFactCase,
              value: entry.caseId ?? dash,
            ),
            KezinCaseFact(
              label: l10n.actionLogFactRule,
              value: entry.ruleCode ?? dash,
            ),
            KezinCaseFact(
              label: l10n.actionLogFactReason,
              value: entry.reason ?? dash,
            ),
            KezinCaseFact(
              label: l10n.actionLogFactEvidence,
              value: entry.evidenceRef ?? dash,
            ),
            KezinCaseFact(
              label: l10n.actionLogFactAuthorityOrder,
              value: entry.authorityOrderRef ?? dash,
            ),
            KezinCaseFact(
              label: l10n.actionLogFactRequest,
              value: entry.requestId ?? dash,
            ),
          ],
        ),
        _LogEntryLinks(entry: entry),
        KezinCaseSection(
          title: l10n.actionLogDetailsTitle,
          child: SelectableText(
            const JsonEncoder.withIndent('  ').convert(entry.details),
            style: context.kezinText.bodySmall,
          ),
        ),
        KezinCaseSection(
          title: l10n.actionLogChainHashTitle,
          child: SelectableText(
            entry.entryHash,
            semanticsLabel: l10n.actionLogChainHashSemantics(entry.entryHash),
            style: context.kezinText.bodySmall,
          ),
        ),
      ],
    );
  }
}
