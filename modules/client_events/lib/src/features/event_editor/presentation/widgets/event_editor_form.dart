import 'package:client_events/src/common/presentation/extensions/client_events_context_x.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/event_draft_options.dart';
import 'package:client_events/src/features/event_editor/domain/entities/photo_upload.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:client_events/src/features/event_editor/presentation/extensions/event_editor_issue_texts.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_date_time.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_location_section.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_photos_section.dart';
import 'package:client_events/src/features/event_editor/presentation/widgets/event_editor_restriction_section.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The event form (BRQ-04 S1.2): every change is reported as the whole new
/// [EventDraft]; the owner keeps it. Errors come from [issues].
class EventEditorForm extends StatefulWidget {
  const EventEditorForm({
    required this.draft,
    required this.categories,
    required this.categoriesFailed,
    required this.issues,
    required this.onChanged,
    required this.onPickLocation,
    required this.onPickMeetingPoint,
    required this.onAddPhotos,
    required this.onDismissUpload,
    this.uploads = const [],
    this.visibilityLocked = false,
    super.key,
  });

  final EventDraft draft;
  final List<CatalogCategory> categories;
  final bool categoriesFailed;
  final EventEditorIssueTexts issues;
  final ValueChanged<EventDraft> onChanged;

  /// Opens the Event Location picker (Story 105.2).
  final VoidCallback onPickLocation;
  final VoidCallback onPickMeetingPoint;

  /// Opens the device photo picker (Story 105.3).
  final VoidCallback onAddPhotos;
  final ValueChanged<String> onDismissUpload;
  final List<PhotoUpload> uploads;

  /// The type cannot change after publication (BRQ-04 §4.7).
  final bool visibilityLocked;

  @override
  State<EventEditorForm> createState() => _EventEditorFormState();
}

class _EventEditorFormState extends State<EventEditorForm> {
  late final TextEditingController _title = TextEditingController(
    text: widget.draft.title,
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.draft.description,
  );
  late final TextEditingController _capacity = TextEditingController(
    text: widget.draft.capacity?.toString() ?? '',
  );
  late final TextEditingController _equipment = TextEditingController(
    text: widget.draft.equipment,
  );

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _capacity.dispose();
    _equipment.dispose();
    super.dispose();
  }

  EventDraft get _draft => widget.draft;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final issues = widget.issues;
    final draft = _draft;
    return ListView(
      padding: const EdgeInsets.all(KezinSpacing.spacing16),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KezinSpacing.spacing16,
          children: [
            KezinSelectField<DraftVisibility>(
              label: l10n.eventEditorVisibilityLabel,
              value: draft.visibility,
              required: true,
              availability: widget.visibilityLocked
                  ? KezinFieldAvailability.readOnly
                  : KezinFieldAvailability.enabled,
              useRootNavigator: true,
              errorText: issues[EventDraftField.visibility],
              options: [
                KezinSelectOption(
                  value: DraftVisibility.public,
                  label: l10n.eventEditorVisibilityPublic,
                ),
                KezinSelectOption(
                  value: DraftVisibility.private,
                  label: l10n.eventEditorVisibilityPrivate,
                ),
              ],
              onChanged: (value) =>
                  widget.onChanged(draft.copyWith(visibility: value)),
            ),
            KezinTextField(
              label: l10n.eventEditorTitleLabel,
              controller: _title,
              required: true,
              showCounter: true,
              maxLength: EventDraftRules.titleMax + 20,
              errorText: issues[EventDraftField.title],
              textCapitalization: TextCapitalization.sentences,
              onChanged: (value) =>
                  widget.onChanged(draft.copyWith(title: value)),
            ),
            KezinTextArea(
              label: l10n.eventEditorDescriptionLabel,
              controller: _description,
              required: true,
              maxLength: EventDraftRules.descriptionMax + 200,
              errorText: issues[EventDraftField.description],
              onChanged: (value) =>
                  widget.onChanged(draft.copyWith(description: value)),
            ),
            KezinSelectField<String>(
              label: l10n.eventEditorCategoryLabel,
              placeholder: l10n.eventEditorCategoryPlaceholder,
              emptyText: l10n.eventEditorCategoriesEmpty,
              value: draft.categoryId,
              required: true,
              useRootNavigator: true,
              helperText: widget.categoriesFailed
                  ? l10n.eventEditorCategoriesFailed
                  : null,
              errorText: issues[EventDraftField.category],
              options: [
                for (final category in widget.categories)
                  KezinSelectOption(value: category.id, label: category.name),
              ],
              onChanged: (value) =>
                  widget.onChanged(draft.copyWith(categoryId: value)),
            ),
            EventEditorLocationSection(
              draft: draft,
              issues: issues,
              onChanged: widget.onChanged,
              onPickLocation: widget.onPickLocation,
              onPickMeetingPoint: widget.onPickMeetingPoint,
            ),
            EventEditorDateTime(
              dateLabel: l10n.eventEditorStartDate,
              timeLabel: l10n.eventEditorStartTime,
              value: draft.startAt,
              errorText: issues[EventDraftField.startAt],
              onChanged: (value) =>
                  widget.onChanged(draft.copyWith(startAt: value)),
            ),
            EventEditorDateTime(
              dateLabel: l10n.eventEditorEndDate,
              timeLabel: l10n.eventEditorEndTime,
              value: draft.endAt,
              errorText: issues[EventDraftField.endAt],
              onChanged: (value) =>
                  widget.onChanged(draft.copyWith(endAt: value)),
            ),
            KezinTextField(
              label: l10n.eventEditorCapacityLabel,
              controller: _capacity,
              required: true,
              keyboardType: TextInputType.number,
              inputFormatters: digitsOnly,
              helperText: l10n.eventEditorCapacityHelper,
              errorText: issues[EventDraftField.capacity],
              onChanged: (value) => widget.onChanged(
                draft.copyWith(capacity: int.tryParse(value)),
              ),
            ),
            KezinSelectField<DraftJoinPolicy>(
              label: l10n.eventEditorJoinPolicyLabel,
              value: draft.joinPolicy,
              required: true,
              useRootNavigator: true,
              options: [
                KezinSelectOption(
                  value: DraftJoinPolicy.open,
                  label: l10n.eventEditorJoinOpen,
                ),
                KezinSelectOption(
                  value: DraftJoinPolicy.approval,
                  label: l10n.eventEditorJoinApproval,
                ),
              ],
              onChanged: (value) => widget.onChanged(
                draft.copyWith(joinPolicy: value ?? draft.joinPolicy),
              ),
            ),
            if (draft.joinPolicyAdjusted)
              KezinBanner(title: l10n.eventEditorJoinAdjusted),
            KezinMultiSelect<DraftLanguage>(
              label: l10n.eventEditorLanguagesLabel,
              placeholder: l10n.eventEditorLanguagesPlaceholder,
              addLabel: l10n.eventEditorLanguagesAdd,
              doneLabel: l10n.eventEditorPickerDone,
              required: true,
              useRootNavigator: true,
              errorText: issues[EventDraftField.languages],
              options: [
                KezinSelectOption(
                  value: DraftLanguage.ru,
                  label: l10n.eventEditorLanguageRu,
                ),
                KezinSelectOption(
                  value: DraftLanguage.kk,
                  label: l10n.eventEditorLanguageKk,
                ),
                KezinSelectOption(
                  value: DraftLanguage.en,
                  label: l10n.eventEditorLanguageEn,
                ),
                KezinSelectOption(
                  value: DraftLanguage.other,
                  label: l10n.eventEditorLanguageOther,
                ),
              ],
              values: draft.languages.toList(),
              onChanged: (values) =>
                  widget.onChanged(draft.copyWith(languages: values.toSet())),
            ),
            EventEditorPhotosSection(
              photos: draft.photos,
              altText: draft.photosAltText,
              altTextError: issues[EventDraftField.photos],
              uploads: widget.uploads,
              onChanged: (photos) =>
                  widget.onChanged(draft.copyWith(photos: photos)),
              onAltTextChanged: (value) =>
                  widget.onChanged(draft.copyWith(photosAltText: value)),
              onAdd: widget.onAddPhotos,
              onDismissUpload: widget.onDismissUpload,
            ),
            EventEditorRestrictionSection(
              restriction: draft.restriction,
              issues: issues,
              onChanged: (value) => widget.onChanged(
                value == null
                    ? draft.copyWith(restriction: null)
                    : draft.copyWith(restriction: value),
              ),
            ),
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
                  widget.onChanged(draft.copyWith(skillLevel: value)),
            ),
            KezinTextField(
              label: l10n.eventEditorEquipmentLabel,
              controller: _equipment,
              placeholder: l10n.eventEditorEquipmentPlaceholder,
              errorText: issues[EventDraftField.equipment],
              onChanged: (value) =>
                  widget.onChanged(draft.copyWith(equipment: value)),
            ),
          ],
        ),
      ],
    );
  }
}
