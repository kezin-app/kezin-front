import 'dart:async';

import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/incident_mutation_state.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/record_step/record_step_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/extensions/incident_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which an admin marks a checklist step done with its time and
/// evidence, or adds a note (BRQ-13 S5 step 3, R6, A14). "Assess" asks for the
/// classification. The fields are checked before any request; the server's
/// errors (the order of the steps, a closed incident) are written in the
/// dialog. It completes with the updated incident, or with null.
abstract final class IncidentStepDialog {
  static Future<Incident?> show(
    BuildContext context, {
    required String incidentId,
    required IncidentStepKind kind,
  }) async {
    final bloc = sl<RecordStepBloc>();
    try {
      return await KezinDialog.show<Incident>(
        context,
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: IncidentStepDialogContent(incidentId: incidentId, kind: kind),
        ),
      );
    } finally {
      unawaited(bloc.close());
    }
  }
}

enum _Field { classification, doneAt, note, evidence }

class IncidentStepDialogContent extends StatefulWidget {
  const IncidentStepDialogContent({
    required this.incidentId,
    required this.kind,
    super.key,
  });

  final String incidentId;
  final IncidentStepKind kind;

  @override
  State<IncidentStepDialogContent> createState() =>
      _IncidentStepDialogContentState();
}

class _IncidentStepDialogContentState extends State<IncidentStepDialogContent> {
  final _now = DateTime.now();
  final _timeFocus = FocusNode();
  final _note = TextEditingController();
  final _evidence = TextEditingController();
  late DateTime? _date = DateUtils.dateOnly(_now);
  late TimeOfDay? _time = TimeOfDay.fromDateTime(_now);
  IncidentClassification? _classification;
  Set<_Field> _errors = {};
  String? _failureMessage;

  bool get _isNote => widget.kind == IncidentStepKind.note;
  bool get _isAssess => widget.kind == IncidentStepKind.assess;

  @override
  void dispose() {
    _timeFocus.dispose();
    _note.dispose();
    _evidence.dispose();
    super.dispose();
  }

  /// Null while the fields hold no date or no time.
  DateTime? get _doneAt {
    final date = _date;
    final time = _time;
    return date == null || time == null
        ? null
        : DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  void _submit() {
    final doneAt = _doneAt;
    final note = _note.text.trim();
    final evidence = _evidence.text.trim();
    final errors = <_Field>{
      if (_isAssess &&
          (_classification == null ||
              _classification == IncidentClassification.undetermined))
        _Field.classification,
      if (doneAt == null) _Field.doneAt,
      if ((_isNote && note.isEmpty) || note.length > IncidentStepRules.noteMax)
        _Field.note,
      if (evidence.length > IncidentStepRules.evidenceMax) _Field.evidence,
    };
    setState(() {
      _errors = errors;
      _failureMessage = null;
    });
    if (errors.isNotEmpty || doneAt == null) return;
    context.read<RecordStepBloc>().add(
      RecordStepSubmittedEvent(
        incidentId: widget.incidentId,
        request: RecordStepRequest(
          kind: widget.kind,
          doneAt: doneAt,
          note: _note.text,
          evidenceRef: _evidence.text,
          classification: _isAssess ? _classification : null,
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
    setState(() => _failureMessage = failure.incidentMessage(context.l10n));
  }

  bool get _isDirty =>
      _classification != null ||
      _note.text.trim().isNotEmpty ||
      _evidence.text.trim().isNotEmpty ||
      _date != DateUtils.dateOnly(_now) ||
      _time != TimeOfDay.fromDateTime(_now);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final step = widget.kind.label(l10n);
    return BlocConsumer<RecordStepBloc, IncidentMutationState>(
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
            title: _isNote
                ? l10n.incidentNoteDialogTitle
                : l10n.incidentStepDialogTitle(step),
            description: _isNote
                ? l10n.incidentNoteDialogDescription
                : l10n.incidentStepDialogDescription,
            primaryAction: KezinOverlayAction<Incident>(
              label: l10n.incidentStepSubmit,
              closes: false,
              enabled: !busy,
              loading: busy,
              onPressed: _submit,
            ),
            secondaryAction: KezinOverlayAction<Incident>(
              label: l10n.incidentStepCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing16,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: KezinSpacing.spacing16,
                  children: [
                    Expanded(
                      child: KezinDateField(
                        label: l10n.incidentStepDoneDate,
                        value: _date,
                        firstDate: DateTime(_now.year - 2),
                        lastDate: DateUtils.dateOnly(_now),
                        confirmLabel: l10n.incidentStepConfirm,
                        required: true,
                        errorText: _errors.contains(_Field.doneAt)
                            ? l10n.incidentErrorDateTimeRequired
                            : null,
                        onChanged: (value) => setState(() => _date = value),
                        onCompleted: _timeFocus.requestFocus,
                        availability: availability,
                      ),
                    ),
                    Expanded(
                      child: KezinTimeField(
                        label: l10n.incidentStepDoneTime,
                        value: _time,
                        confirmLabel: l10n.incidentStepConfirm,
                        required: true,
                        onChanged: (value) => setState(() => _time = value),
                        focusNode: _timeFocus,
                        availability: availability,
                      ),
                    ),
                  ],
                ),
                if (_isAssess)
                  KezinRadioGroup<IncidentClassification>(
                    groupValue: _classification,
                    semanticLabel: l10n.incidentStepClassification,
                    onChanged: (value) {
                      if (!busy) setState(() => _classification = value);
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: KezinSpacing.spacing8,
                      children: [
                        for (final value in const [
                          IncidentClassification.personalDataBreach,
                          IncidentClassification.notPersonalDataBreach,
                        ])
                          KezinRadio<IncidentClassification>(
                            value: value,
                            label: value.label(l10n),
                            availability: availability,
                          ),
                        if (_errors.contains(_Field.classification))
                          Text(
                            l10n.incidentStepErrorClassification,
                            style: context.kezinText.bodySmall?.copyWith(
                              color: context.kezinColors.error,
                            ),
                          ),
                      ],
                    ),
                  ),
                KezinTextField(
                  label: l10n.incidentStepEvidence,
                  controller: _evidence,
                  helperText: l10n.incidentStepEvidenceHelper,
                  errorText: _errors.contains(_Field.evidence)
                      ? l10n.incidentStepErrorEvidence
                      : null,
                  maxLength: IncidentStepRules.evidenceMax,
                  availability: availability,
                ),
                KezinTextArea(
                  label: l10n.incidentStepNote,
                  controller: _note,
                  required: _isNote,
                  errorText: _errors.contains(_Field.note)
                      ? l10n.incidentStepErrorNote
                      : null,
                  maxLength: IncidentStepRules.noteMax,
                  availability: availability,
                ),
                if (_failureMessage != null)
                  KezinBanner(
                    tone: KezinBannerTone.error,
                    title: l10n.incidentStepErrorTitle,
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
