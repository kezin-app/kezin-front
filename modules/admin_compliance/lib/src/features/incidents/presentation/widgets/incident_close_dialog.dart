import 'dart:async';

import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/common/presentation/extensions/compliance_labels_x.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/close_incident/close_incident_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident_mutation_state.dart';
import 'package:admin_compliance/src/features/incidents/presentation/extensions/incident_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which an admin closes an incident (BRQ-13 S5 step 4, A14,
/// R6): the root cause and the fix, or for an incident assessed as not a
/// personal-data breach the justification as well, with no authority
/// notification. Closing is irreversible, so the dialog says so. The texts
/// are checked before any request; the server's `INCIDENT_STEPS_INCOMPLETE`
/// is written with the steps that are missing and `INCIDENT_CLOSED` with its
/// message; then the onAlreadyClosed callback runs when the dialog is
/// dismissed, so the screen can read the incident again. It completes with
/// the closed incident, or with null.
abstract final class IncidentCloseDialog {
  static Future<Incident?> show(
    BuildContext context, {
    required Incident incident,
    VoidCallback? onAlreadyClosed,
  }) async {
    final bloc = sl<CloseIncidentBloc>();
    try {
      return await KezinDialog.show<Incident>(
        context,
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: IncidentCloseDialogContent(incident: incident),
        ),
      );
    } finally {
      if (bloc.state.failure?.complianceErrorCode == 'INCIDENT_CLOSED') {
        onAlreadyClosed?.call();
      }
      unawaited(bloc.close());
    }
  }
}

enum _Field { rootCause, fix, justification }

class IncidentCloseDialogContent extends StatefulWidget {
  const IncidentCloseDialogContent({required this.incident, super.key});

  final Incident incident;

  @override
  State<IncidentCloseDialogContent> createState() =>
      _IncidentCloseDialogContentState();
}

class _IncidentCloseDialogContentState
    extends State<IncidentCloseDialogContent> {
  final _rootCause = TextEditingController();
  final _fix = TextEditingController();
  final _justification = TextEditingController();
  Set<_Field> _errors = {};
  String? _failureMessage;

  bool get _notBreach =>
      widget.incident.summary.classification ==
      IncidentClassification.notPersonalDataBreach;

  @override
  void dispose() {
    _rootCause.dispose();
    _fix.dispose();
    _justification.dispose();
    super.dispose();
  }

  bool _invalid(TextEditingController controller) {
    final length = controller.text.trim().length;
    return length < IncidentCloseRules.textMin ||
        length > IncidentCloseRules.textMax;
  }

  void _submit() {
    final errors = <_Field>{
      if (_invalid(_rootCause)) _Field.rootCause,
      if (_invalid(_fix)) _Field.fix,
      if (_notBreach && _invalid(_justification)) _Field.justification,
    };
    setState(() {
      _errors = errors;
      _failureMessage = null;
    });
    if (errors.isNotEmpty) return;
    context.read<CloseIncidentBloc>().add(
      CloseIncidentSubmittedEvent(
        incidentId: widget.incident.incidentId,
        classification: widget.incident.summary.classification,
        request: CloseIncidentRequest(
          rootCause: _rootCause.text,
          fix: _fix.text,
          notBreachJustification: _notBreach ? _justification.text : null,
        ),
      ),
    );
  }

  void _onResult(BuildContext context, IncidentMutationState state) {
    final failure = state.failure;
    final saved = state.saved;
    if (failure == null) {
      if (saved != null) Navigator.of(context, rootNavigator: true).pop(saved);
      return;
    }
    final l10n = context.l10n;
    final incomplete =
        failure.complianceErrorCode == 'INCIDENT_STEPS_INCOMPLETE';
    final missing = widget.incident.stepsMissingToClose;
    setState(
      () => _failureMessage = incomplete
          ? missing.isEmpty
                ? l10n.incidentErrorStepsIncompleteGeneric
                : l10n.incidentErrorStepsIncomplete(
                    [for (final kind in missing) kind.label(l10n)].join(', '),
                  )
          : failure.incidentMessage(l10n),
    );
  }

  bool get _isDirty =>
      _rootCause.text.trim().isNotEmpty ||
      _fix.text.trim().isNotEmpty ||
      _justification.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<CloseIncidentBloc, IncidentMutationState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onResult,
      builder: (context, state) {
        final busy = state.status.isLoading;
        final availability = busy
            ? KezinFieldAvailability.disabled
            : KezinFieldAvailability.enabled;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<Incident>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: l10n.incidentCloseTitle,
            description: l10n.incidentCloseDescription,
            primaryAction: KezinOverlayAction<Incident>(
              label: l10n.incidentCloseSubmit,
              closes: false,
              destructive: true,
              enabled: !busy,
              loading: busy,
              onPressed: _submit,
            ),
            secondaryAction: KezinOverlayAction<Incident>(
              label: l10n.incidentCloseCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing16,
              children: [
                if (_notBreach)
                  KezinBanner(title: l10n.incidentCloseNotBreachNote),
                KezinTextArea(
                  label: l10n.incidentCloseRootCause,
                  controller: _rootCause,
                  required: true,
                  helperText: l10n.incidentCloseTextHelper,
                  errorText: _errors.contains(_Field.rootCause)
                      ? l10n.incidentCloseTextError
                      : null,
                  maxLength: IncidentCloseRules.textMax,
                  availability: availability,
                ),
                KezinTextArea(
                  label: l10n.incidentCloseFix,
                  controller: _fix,
                  required: true,
                  helperText: l10n.incidentCloseTextHelper,
                  errorText: _errors.contains(_Field.fix)
                      ? l10n.incidentCloseTextError
                      : null,
                  maxLength: IncidentCloseRules.textMax,
                  availability: availability,
                ),
                if (_notBreach)
                  KezinTextArea(
                    label: l10n.incidentCloseJustification,
                    controller: _justification,
                    required: true,
                    helperText: l10n.incidentCloseTextHelper,
                    errorText: _errors.contains(_Field.justification)
                        ? l10n.incidentCloseTextError
                        : null,
                    maxLength: IncidentCloseRules.textMax,
                    availability: availability,
                  ),
                if (_failureMessage != null)
                  KezinBanner(
                    tone: KezinBannerTone.error,
                    title: l10n.incidentCloseErrorTitle,
                    message: _failureMessage,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
