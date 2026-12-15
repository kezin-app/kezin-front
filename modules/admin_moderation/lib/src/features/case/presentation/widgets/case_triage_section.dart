import 'package:admin_moderation/src/common/domain/entities/report_severity.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/widgets/moderation_readable_width.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/usecases/triage_case_use_case.dart';
import 'package:admin_moderation/src/features/case/presentation/blocs/case_triage/case_triage_bloc.dart';
import 'package:admin_moderation/src/features/case/presentation/extensions/case_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// Triage of a case that is not closed (BRQ-13 S1 step 4, R5, A5): the
/// suggested severity and the repetition count the server sent, the choice
/// S1 to S4 and an optional note. The server recomputes the target
/// deadline; the legal deadline does not change. Offered by the case page
/// only to the roles that may triage.
class CaseTriageSection extends StatefulWidget {
  const CaseTriageSection({
    required this.detail,
    this.isMainStep = true,
    super.key,
  });

  final CaseDetail detail;

  /// Whether this is the next step of the case: its button is filled.
  final bool isMainStep;

  @override
  State<CaseTriageSection> createState() => _CaseTriageSectionState();
}

class _CaseTriageSectionState extends State<CaseTriageSection> {
  final _note = TextEditingController();
  ReportSeverity? _severity;

  @override
  void initState() {
    super.initState();
    _severity = _chosen(widget.detail);
  }

  @override
  void didUpdateWidget(CaseTriageSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.detail;
    final now = widget.detail;
    if (before.severity != now.severity ||
        before.triagedAt != now.triagedAt ||
        before.status != now.status) {
      // The server answered: the new severity is the choice.
      _severity = _chosen(now);
    }
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  /// The severity staff already set; before that the case has only the
  /// default of its category, so nothing is chosen until staff choose.
  static ReportSeverity? _chosen(CaseDetail detail) =>
      detail.isSeverityTriaged ? detail.severity : null;

  bool get _isDirty =>
      _severity != _chosen(widget.detail) || _note.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.kezinColors;
    final text = context.kezinText;
    final guidance = widget.detail.severityGuidance;
    final suggested = guidance.suggestedSeverity;
    final busy = context.select<CaseTriageBloc, bool>(
      (bloc) => bloc.state.status.isLoading,
    );
    final chosen = _severity;
    return AdminUnsavedGuard(
      isDirty: () => _isDirty,
      child: BlocListener<CaseTriageBloc, CaseTriageState>(
        listenWhen: (previous, current) => previous.status != current.status,
        // The note was sent with the severity.
        listener: (context, state) {
          if (state.status is SuccessStateStatus) _note.clear();
        },
        child: KezinCaseSection(
          title: l10n.caseSectionTriage,
          child: ModerationReadableWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: KezinSpacing.spacing16,
              children: [
                Text(
                  l10n.caseTriageIntro,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (suggested != null)
                  Text(
                    l10n.caseTriageSuggested(suggested.code),
                    style: text.bodyMedium?.copyWith(color: scheme.onSurface),
                  ),
                Text(
                  l10n.caseTriageRepetition(
                    guidance.sameLevelActionsLast12Months,
                  ),
                  style: text.bodyMedium?.copyWith(color: scheme.onSurface),
                ),
                Text(
                  l10n.caseTriageRule,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                KezinRadioGroup<ReportSeverity>(
                  groupValue: chosen,
                  semanticLabel: l10n.caseTriageGroupLabel,
                  onChanged: (value) {
                    if (!busy) setState(() => _severity = value);
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final severity in ReportSeverity.values)
                        KezinRadio<ReportSeverity>(
                          value: severity,
                          label: severity.code,
                          description: severity.meaning(l10n),
                          availability: busy
                              ? KezinFieldAvailability.disabled
                              : KezinFieldAvailability.enabled,
                        ),
                    ],
                  ),
                ),
                KezinTextArea(
                  label: l10n.caseTriageNoteLabel,
                  helperText: l10n.caseTriageNoteHelper,
                  controller: _note,
                  maxLength: TriageCaseUseCase.noteMaxLength,
                  availability: busy
                      ? KezinFieldAvailability.disabled
                      : KezinFieldAvailability.enabled,
                ),
                KezinButton(
                  label: l10n.caseTriageSubmit,
                  type: widget.isMainStep
                      ? KezinButtonType.primary
                      : KezinButtonType.outlined,
                  size: KezinButtonSize.small,
                  expand: false,
                  loading: busy,
                  onPressed: busy || chosen == null
                      ? null
                      : () => context.read<CaseTriageBloc>().add(
                          CaseTriageSubmittedEvent(
                            caseId: widget.detail.caseId,
                            severity: chosen,
                            note: _note.text,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
