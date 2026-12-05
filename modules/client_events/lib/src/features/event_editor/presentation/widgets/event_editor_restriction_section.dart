import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/extensions/event_editor_issue_texts.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_date_time.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The optional restriction from the closed list (BRQ-04 R5): a checkbox
/// (never a switch) reveals an age range, a gender and the mandatory
/// justification. Unchecking drops the restriction.
class EventEditorRestrictionSection extends StatefulWidget {
  const EventEditorRestrictionSection({
    required this.restriction,
    required this.issues,
    required this.onChanged,
    super.key,
  });

  final DraftRestriction? restriction;
  final EventEditorIssueTexts issues;
  final ValueChanged<DraftRestriction?> onChanged;

  @override
  State<EventEditorRestrictionSection> createState() =>
      _EventEditorRestrictionSectionState();
}

class _EventEditorRestrictionSectionState
    extends State<EventEditorRestrictionSection> {
  late final TextEditingController _ageMin = TextEditingController(
    text: widget.restriction?.ageMin?.toString() ?? '',
  );
  late final TextEditingController _ageMax = TextEditingController(
    text: widget.restriction?.ageMax?.toString() ?? '',
  );

  @override
  void dispose() {
    _ageMin.dispose();
    _ageMax.dispose();
    super.dispose();
  }

  DraftRestriction get _current =>
      widget.restriction ?? const DraftRestriction();

  void _toggle({required bool checked}) {
    if (checked) {
      widget.onChanged(const DraftRestriction());
    } else {
      _ageMin.clear();
      _ageMax.clear();
      widget.onChanged(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final restriction = widget.restriction;
    final issues = widget.issues;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing16,
      children: [
        KezinCheckbox(
          selection: restriction == null
              ? KezinCheckboxSelection.unchecked
              : KezinCheckboxSelection.checked,
          label: l10n.eventEditorRestrictionCheckbox,
          description: l10n.eventEditorRestrictionDescription,
          onChanged: (checked) => _toggle(checked: checked),
        ),
        if (restriction != null) ...[
          if (issues[EventDraftField.restriction] case final text?)
            KezinBanner(title: text, tone: KezinBannerTone.error),
          KezinTextField(
            label: l10n.eventEditorAgeMinLabel,
            controller: _ageMin,
            keyboardType: TextInputType.number,
            inputFormatters: digitsOnly,
            errorText: issues[EventDraftField.ageMin],
            placeholder: '${EventDraftRules.adultAge}',
            onChanged: (value) => widget.onChanged(
              _current.copyWith(ageMin: int.tryParse(value)),
            ),
          ),
          KezinTextField(
            label: l10n.eventEditorAgeMaxLabel,
            controller: _ageMax,
            keyboardType: TextInputType.number,
            inputFormatters: digitsOnly,
            errorText: issues[EventDraftField.ageMax],
            onChanged: (value) => widget.onChanged(
              _current.copyWith(ageMax: int.tryParse(value)),
            ),
          ),
          KezinSelectField<DraftGender>(
            label: l10n.eventEditorGenderLabel,
            placeholder: l10n.eventEditorGenderPlaceholder,
            value: restriction.gender,
            clearable: true,
            useRootNavigator: true,
            options: [
              KezinSelectOption(
                value: DraftGender.female,
                label: l10n.eventEditorGenderFemale,
              ),
              KezinSelectOption(
                value: DraftGender.male,
                label: l10n.eventEditorGenderMale,
              ),
            ],
            onChanged: (gender) =>
                widget.onChanged(_current.copyWith(gender: gender)),
          ),
          KezinSelectField<DraftJustification>(
            label: l10n.eventEditorJustificationLabel,
            placeholder: l10n.eventEditorJustificationPlaceholder,
            value: restriction.justification,
            required: true,
            useRootNavigator: true,
            errorText: issues[EventDraftField.justification],
            options: [
              KezinSelectOption(
                value: DraftJustification.comfortAndTrust,
                label: l10n.eventEditorJustificationComfort,
              ),
              KezinSelectOption(
                value: DraftJustification.ageAppropriate,
                label: l10n.eventEditorJustificationAge,
              ),
              KezinSelectOption(
                value: DraftJustification.venueOrLegal,
                label: l10n.eventEditorJustificationVenue,
              ),
            ],
            onChanged: (justification) => widget.onChanged(
              _current.copyWith(justification: justification),
            ),
          ),
        ],
      ],
    );
  }
}
