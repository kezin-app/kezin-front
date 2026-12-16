import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_editor_block.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/blocs/event_editor/event_editor_bloc.dart';
import 'package:client_events/src/features/event_editor/presentation/helpers/event_editor_texts.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/sheets/event_editor_sheet_frame.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Who a restriction lets join: one of the closed list (BRQ-04 R5).
enum _RestrictionKind { women, men, age }

/// «Дополнительно» (Figma `Editor/Sheet/Extras`): the restriction from the
/// closed list with its required justification (R5, FR-042), the skill
/// level, the equipment and the cost outside the app (A4). All optional; none
/// counts in «Осталось заполнить» (R20). Both toggles are checkboxes, never
/// switches. A restriction cannot be added to an event people joined (A9).
class EventEditorExtrasSheet extends StatefulWidget {
  const EventEditorExtrasSheet({super.key});

  @override
  State<EventEditorExtrasSheet> createState() => _EventEditorExtrasSheetState();
}

class _EventEditorExtrasSheetState extends State<EventEditorExtrasSheet> {
  static final List<TextInputFormatter> _age = [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(3),
  ];
  static final List<TextInputFormatter> _amount = [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(9),
  ];

  late final EventDraft _initial = context.read<EventEditorBloc>().state.draft;
  late final TextEditingController _ageMin = TextEditingController(
    text: _initial.restriction?.ageMin?.toString() ?? '',
  );
  late final TextEditingController _ageMax = TextEditingController(
    text: _initial.restriction?.ageMax?.toString() ?? '',
  );
  late final TextEditingController _equipment = TextEditingController(
    text: _initial.equipment,
  );
  late final TextEditingController _costAmount = TextEditingController(
    text: _initial.costOutside?.amountKzt?.toString() ?? '',
  );
  late final TextEditingController _costCovers = TextEditingController(
    text: _initial.costOutside?.covers ?? '',
  );

  /// «По возрасту» was chosen and no age is typed yet.
  late bool _byAge =
      _initial.restriction != null &&
      _initial.restriction?.gender == null &&
      !(_initial.restriction?.isEmpty ?? true);

  @override
  void dispose() {
    _ageMin.dispose();
    _ageMax.dispose();
    _equipment.dispose();
    _costAmount.dispose();
    _costCovers.dispose();
    super.dispose();
  }

  void _change(EventDraft Function(EventDraft draft) update) {
    final bloc = context.read<EventEditorBloc>();
    bloc.add(EventEditorEvent.changed(update(bloc.state.draft)));
  }

  void _restriction(DraftRestriction Function(DraftRestriction value) update) =>
      _change(
        (draft) => draft.copyWith(
          restriction: update(draft.restriction ?? const DraftRestriction()),
        ),
      );

  void _cost(DraftCostOutside Function(DraftCostOutside value) update) =>
      _change(
        (draft) => draft.copyWith(
          costOutside: update(draft.costOutside ?? const DraftCostOutside()),
        ),
      );

  void _toggleRestriction({required bool checked}) {
    _ageMin.clear();
    _ageMax.clear();
    setState(() => _byAge = false);
    _change(
      (draft) => draft.copyWith(
        restriction: checked ? const DraftRestriction() : null,
      ),
    );
  }

  void _chooseKind(_RestrictionKind? kind) {
    if (kind != _RestrictionKind.age) {
      _ageMin.clear();
      _ageMax.clear();
    }
    setState(() => _byAge = kind == _RestrictionKind.age);
    _restriction(
      (value) => switch (kind) {
        _RestrictionKind.women => DraftRestriction(
          gender: DraftGender.female,
          justification: value.justification,
        ),
        _RestrictionKind.men => DraftRestriction(
          gender: DraftGender.male,
          justification: value.justification,
        ),
        _ => DraftRestriction(justification: value.justification),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<EventEditorBloc>().state;
    final draft = state.draft;
    final restriction = draft.restriction;
    final cost = draft.costOutside;
    final kind = switch (restriction?.gender) {
      DraftGender.female => _RestrictionKind.women,
      DraftGender.male => _RestrictionKind.men,
      null => _byAge ? _RestrictionKind.age : null,
    };
    final howPaidOptions = [
      l10n.eventEditorCostHowPaidOnSite,
      l10n.eventEditorCostHowPaidTransfer,
      l10n.eventEditorCostHowPaidVenue,
    ];
    final howPaid = cost?.howPaid.trim() ?? '';
    return EventEditorSheetFrame(
      block: EventEditorBlock.extras,
      title: l10n.eventEditorSectionExtra,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing16,
        children: [
          if (state.review.restrictionLocked)
            KezinSelectField<String>(
              label: l10n.eventEditRestrictionLockedLabel,
              value: l10n.eventEditRestrictionLockedValue,
              availability: KezinFieldAvailability.readOnly,
              helperText: l10n.eventEditRestrictionLockedHelper,
              options: [
                KezinSelectOption(
                  value: l10n.eventEditRestrictionLockedValue,
                  label: l10n.eventEditRestrictionLockedValue,
                ),
              ],
            )
          else
            KezinCheckbox(
              selection: restriction == null
                  ? KezinCheckboxSelection.unchecked
                  : KezinCheckboxSelection.checked,
              label: l10n.eventEditorRestrictionCheckbox,
              description: l10n.eventEditorRestrictionDescription,
              onChanged: (checked) => _toggleRestriction(checked: checked),
            ),
          if (restriction != null && !state.review.restrictionLocked) ...[
            KezinSelectField<_RestrictionKind>(
              label: l10n.eventEditorRestrictionWho,
              placeholder: l10n.eventEditorJustificationPlaceholder,
              value: kind,
              required: true,
              useRootNavigator: true,
              errorText: editorIssueText(
                context,
                state,
                EventDraftField.restriction,
              ),
              options: [
                KezinSelectOption(
                  value: _RestrictionKind.women,
                  label: l10n.eventEditorRestrictionWomen,
                ),
                KezinSelectOption(
                  value: _RestrictionKind.men,
                  label: l10n.eventEditorRestrictionMen,
                ),
                KezinSelectOption(
                  value: _RestrictionKind.age,
                  label: l10n.eventEditorRestrictionAge,
                ),
              ],
              onChanged: _chooseKind,
            ),
            if (kind == _RestrictionKind.age) ...[
              KezinTextField(
                label: l10n.eventEditorAgeMinLabel,
                controller: _ageMin,
                keyboardType: TextInputType.number,
                inputFormatters: _age,
                placeholder: '${EventDraftRules.adultAge}',
                errorText: editorIssueText(
                  context,
                  state,
                  EventDraftField.ageMin,
                ),
                onChanged: (value) => _restriction(
                  (current) => current.copyWith(ageMin: int.tryParse(value)),
                ),
              ),
              KezinTextField(
                label: l10n.eventEditorAgeMaxLabel,
                controller: _ageMax,
                keyboardType: TextInputType.number,
                inputFormatters: _age,
                errorText: editorIssueText(
                  context,
                  state,
                  EventDraftField.ageMax,
                ),
                onChanged: (value) => _restriction(
                  (current) => current.copyWith(ageMax: int.tryParse(value)),
                ),
              ),
            ],
            KezinSelectField<DraftJustification>(
              label: l10n.eventEditorJustificationLabel,
              placeholder: l10n.eventEditorJustificationPlaceholder,
              value: restriction.justification,
              required: true,
              useRootNavigator: true,
              errorText: editorIssueText(
                context,
                state,
                EventDraftField.justification,
              ),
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
              onChanged: (value) => _restriction(
                (current) => current.copyWith(justification: value),
              ),
            ),
          ],
          KezinSelectField<DraftSkillLevel>(
            label: l10n.eventEditorSkillLabel,
            placeholder: l10n.eventEditorSkillPlaceholder,
            value: draft.skillLevel,
            clearable: true,
            useRootNavigator: true,
            options: [
              KezinSelectOption(
                value: DraftSkillLevel.any,
                label: l10n.eventEditorSkillAny,
              ),
              KezinSelectOption(
                value: DraftSkillLevel.beginner,
                label: l10n.eventEditorSkillBeginner,
              ),
              KezinSelectOption(
                value: DraftSkillLevel.intermediate,
                label: l10n.eventEditorSkillIntermediate,
              ),
              KezinSelectOption(
                value: DraftSkillLevel.advanced,
                label: l10n.eventEditorSkillAdvanced,
              ),
            ],
            onChanged: (value) =>
                _change((draft) => draft.copyWith(skillLevel: value)),
          ),
          KezinTextField(
            label: l10n.eventEditorEquipmentLabel,
            controller: _equipment,
            placeholder: l10n.eventEditorEquipmentPlaceholder,
            helperText: l10n.eventEditorEquipmentHelper,
            errorText: editorIssueText(
              context,
              state,
              EventDraftField.equipment,
            ),
            textCapitalization: TextCapitalization.sentences,
            onChanged: (value) =>
                _change((draft) => draft.copyWith(equipment: value)),
          ),
          KezinCheckbox(
            selection: cost == null
                ? KezinCheckboxSelection.unchecked
                : KezinCheckboxSelection.checked,
            label: l10n.eventEditorCostCheckbox,
            description: l10n.eventEditorCostDescription,
            onChanged: (checked) {
              _costAmount.clear();
              _costCovers.clear();
              _change(
                (draft) => draft.copyWith(
                  costOutside: checked ? const DraftCostOutside() : null,
                ),
              );
            },
          ),
          if (cost != null) ...[
            KezinTextField(
              label: l10n.eventEditorCostAmountLabel,
              controller: _costAmount,
              required: true,
              keyboardType: TextInputType.number,
              inputFormatters: _amount,
              helperText: l10n.eventEditorCostAmountHelper,
              errorText: editorIssueText(
                context,
                state,
                EventDraftField.costAmount,
              ),
              onChanged: (value) => _cost(
                (current) => current.copyWith(amountKzt: int.tryParse(value)),
              ),
            ),
            KezinTextField(
              label: l10n.eventEditorCostCoversLabel,
              controller: _costCovers,
              required: true,
              placeholder: l10n.eventEditorCostCoversPlaceholder,
              errorText: editorIssueText(
                context,
                state,
                EventDraftField.costCovers,
              ),
              textCapitalization: TextCapitalization.sentences,
              onChanged: (value) =>
                  _cost((current) => current.copyWith(covers: value)),
            ),
            KezinSelectField<String>(
              label: l10n.eventEditorCostHowPaidLabel,
              placeholder: l10n.eventEditorJustificationPlaceholder,
              value: howPaid.isEmpty ? null : howPaid,
              clearable: true,
              useRootNavigator: true,
              errorText: editorIssueText(
                context,
                state,
                EventDraftField.costHowPaid,
              ),
              options: [
                // A way of paying written elsewhere stays choosable.
                if (howPaid.isNotEmpty && !howPaidOptions.contains(howPaid))
                  KezinSelectOption(value: howPaid, label: howPaid),
                for (final option in howPaidOptions)
                  KezinSelectOption(value: option, label: option),
              ],
              onChanged: (value) =>
                  _cost((current) => current.copyWith(howPaid: value ?? '')),
            ),
            KezinBanner(title: l10n.eventEditorCostNotice),
          ],
        ],
      ),
    );
  }
}
