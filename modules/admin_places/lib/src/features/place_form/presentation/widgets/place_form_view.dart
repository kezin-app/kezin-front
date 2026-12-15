import 'package:admin_places/src/common/domain/entities/place_enums.dart';
import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/common/presentation/extensions/place_labels_x.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_details.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_draft.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_form_data.dart';
import 'package:admin_places/src/features/place_form/domain/entities/place_form_issue.dart';
import 'package:admin_places/src/features/place_form/domain/usecases/save_place_use_case.dart';
import 'package:admin_places/src/features/place_form/presentation/blocs/place_confirm/place_confirm_bloc.dart';
import 'package:admin_places/src/features/place_form/presentation/blocs/place_save/place_save_bloc.dart';
import 'package:admin_places/src/features/place_form/presentation/controllers/place_form_controller.dart';
import 'package:admin_places/src/features/place_form/presentation/extensions/place_form_labels_x.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_access_editor.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_exceptions_editor.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_form_actions.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_form_grid.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_form_header.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_form_section.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_hours_editor.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_location_field.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_photos_editor.dart';
import 'package:admin_places/src/features/place_form/presentation/widgets/place_text_trio.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The place form (BRQ-13 S6 steps 1-2, 4): the texts in three languages, the
/// kind and subtype, the district, the address and map point, the weekly
/// hours with exceptions of a venue or the access rules of a nature place,
/// how to get there, tips and the event categories. It has no paid
/// placement, promotion or ranking field (BRQ-04 R13). What was typed lives in
/// the [PlaceFormController], so it survives a session that ends and a
/// sign-in again (NFR-08).
class PlaceFormView extends StatefulWidget {
  const PlaceFormView({required this.data, required this.onClose, super.key});

  final PlaceFormData data;

  /// Leaves the form: back to the list.
  final VoidCallback onClose;

  @override
  State<PlaceFormView> createState() => _PlaceFormViewState();
}

class _PlaceFormViewState extends State<PlaceFormView> {
  late final PlaceFormController _controller = PlaceFormController(
    catalog: widget.data.catalog,
    initial: widget.data.place?.draft,
  );

  /// What the form held when it opened, to tell whether something changed.
  late final PlaceDraft _opened;

  /// The input was saved and the form is on its way out.
  bool _saved = false;

  /// The version of the place the typed values started from. It moves only
  /// when this form itself changes the place (the confirmation), never on a
  /// reload, so a change by someone else is noticed on save.
  late PlaceRevision? _revision = widget.data.place?.revision;

  @override
  void initState() {
    super.initState();
    _opened = _controller.toDraft();
  }

  bool get _isDirty => !_saved && _controller.toDraft() != _opened;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    context.read<PlaceSaveBloc>().add(
      PlaceSaveSubmittedEvent(
        SavePlaceParams(
          revision: _revision,
          draft: _controller.toDraft(),
        ),
      ),
    );
  }

  void _confirm() {
    final revision = _revision;
    if (revision == null) return;
    context.read<PlaceConfirmBloc>().add(PlaceConfirmSubmittedEvent(revision));
  }

  void _onSaved(BuildContext context, PlaceSaveState state) {
    if (state.status is! SuccessStateStatus) return;
    KezinSnackbar.show(
      context,
      message: context.l10n.placeFormSaved,
      tone: KezinSnackbarTone.success,
    );
    _saved = true;
    widget.onClose();
  }

  void _onConfirmed(BuildContext context, PlaceConfirmState state) {
    if (state.status is! SuccessStateStatus) return;
    _revision = state.confirmed?.revision ?? _revision;
    KezinSnackbar.show(
      context,
      message: context.l10n.placeFormConfirmed,
      tone: KezinSnackbarTone.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final place = widget.data.place;
    final readOnly = !widget.data.canEdit || (place?.isArchived ?? false);
    final availability = readOnly
        ? KezinFieldAvailability.readOnly
        : KezinFieldAvailability.enabled;
    return AdminUnsavedGuard(
      isDirty: () => _isDirty,
      child: MultiBlocListener(
        listeners: [
          BlocListener<PlaceSaveBloc, PlaceSaveState>(
            listenWhen: (previous, current) =>
                previous.status != current.status,
            listener: _onSaved,
          ),
          BlocListener<PlaceConfirmBloc, PlaceConfirmState>(
            listenWhen: (previous, current) =>
                previous.status != current.status,
            listener: _onConfirmed,
          ),
        ],
        child: BlocBuilder<PlaceConfirmBloc, PlaceConfirmState>(
          builder: (context, confirm) =>
              BlocBuilder<PlaceSaveBloc, PlaceSaveState>(
                builder: (context, save) {
                  final shown = confirm.confirmed ?? place;
                  final issues = save.issues;
                  final confirmFailure = confirm.failure;
                  return ListenableBuilder(
                    listenable: _controller,
                    builder: (context, _) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            child: Align(
                              alignment: AlignmentDirectional.topStart,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: PlaceFormGrid.maxWidth,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: KezinSpacing.spacing24,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    spacing: KezinSpacing.spacing24,
                                    children: [
                                      PlaceFormHeader(
                                        place: shown,
                                        onBack: widget.onClose,
                                        confirming: confirm.status.isLoading,
                                        onConfirm: readOnly || place == null
                                            ? null
                                            : _confirm,
                                      ),
                                      if (confirmFailure != null)
                                        KezinBanner(
                                          tone: KezinBannerTone.error,
                                          title:
                                              l10n.placeFormConfirmErrorTitle,
                                          message: confirmFailure
                                              .placeFormMessage(l10n),
                                        ),
                                      if (!widget.data.canEdit)
                                        KezinBanner(
                                          title: l10n.placeFormReadOnlyRole,
                                        )
                                      else if (place?.isArchived ?? false)
                                        KezinBanner(
                                          tone: KezinBannerTone.warning,
                                          title: l10n.placeFormArchivedNotice,
                                        )
                                      else
                                        KezinBanner(
                                          title:
                                              l10n.placeFormConfirmationNotice,
                                          message:
                                              l10n.placeFormOrganizersNotice,
                                        ),
                                      PlaceFormSection(
                                        title: l10n.placeFormSectionBasics,
                                        children: [
                                          Align(
                                            alignment: AlignmentDirectional
                                                .centerStart,
                                            child: ConstrainedBox(
                                              constraints: const BoxConstraints(
                                                maxWidth:
                                                    KezinSize.fieldDefaultWidth,
                                              ),
                                              child: KezinSegmentedControl(
                                                semanticLabel:
                                                    l10n.placesColumnKind,
                                                segments: [
                                                  KezinSegment(
                                                    label: PlaceKind.nature
                                                        .label(
                                                          l10n,
                                                        ),
                                                  ),
                                                  KezinSegment(
                                                    label: PlaceKind.venue
                                                        .label(
                                                          l10n,
                                                        ),
                                                  ),
                                                ],
                                                selectedIndex: PlaceKind.values
                                                    .indexOf(
                                                      _controller.kind,
                                                    ),
                                                onChanged: (index) {
                                                  if (!readOnly) {
                                                    _controller.setKind(
                                                      PlaceKind.values[index],
                                                    );
                                                  }
                                                },
                                              ),
                                            ),
                                          ),
                                          PlaceFormGrid(
                                            children: [
                                              KezinSelectField<PlaceSubtype>(
                                                label: l10n.placeFormSubtype,
                                                required: true,
                                                value: _controller.subtype,
                                                availability: availability,
                                                options: [
                                                  for (final subtype
                                                      in _controller
                                                          .kind
                                                          .subtypes)
                                                    KezinSelectOption(
                                                      value: subtype,
                                                      label: subtype.label(
                                                        l10n,
                                                      ),
                                                    ),
                                                ],
                                                onChanged: (value) {
                                                  if (value != null) {
                                                    _controller.setSubtype(
                                                      value,
                                                    );
                                                  }
                                                },
                                              ),
                                              KezinSelectField<String>(
                                                label: l10n.placeFormCity,
                                                value: _controller.cityId,
                                                availability:
                                                    readOnly ||
                                                        widget
                                                                .data
                                                                .catalog
                                                                .cities
                                                                .length <=
                                                            1
                                                    ? KezinFieldAvailability
                                                          .readOnly
                                                    : KezinFieldAvailability
                                                          .enabled,
                                                options: [
                                                  for (final city
                                                      in widget
                                                          .data
                                                          .catalog
                                                          .cities)
                                                    KezinSelectOption(
                                                      value: city.id,
                                                      label: city.name,
                                                    ),
                                                ],
                                                onChanged: (value) {
                                                  _controller.cityId = value;
                                                  _controller.changed();
                                                },
                                              ),
                                              KezinSelectField<String>(
                                                label: l10n.placeFormDistrict,
                                                helperText: l10n
                                                    .placeFormDistrictHelper,
                                                value: _controller.districtId,
                                                clearable: true,
                                                placeholder: l10n
                                                    .placeFormPickerEmptyValue,
                                                availability: availability,
                                                options: [
                                                  for (final district
                                                      in widget
                                                          .data
                                                          .catalog
                                                          .districts)
                                                    KezinSelectOption(
                                                      value: district.id,
                                                      label: district.name,
                                                    ),
                                                ],
                                                onChanged:
                                                    _controller.setDistrict,
                                              ),
                                            ],
                                          ),
                                          KezinMultiSelect<String>(
                                            label: l10n.placeFormCategories,
                                            addLabel:
                                                l10n.placeFormCategoriesAdd,
                                            doneLabel:
                                                l10n.placeFormPickerConfirm,
                                            values: _controller.categoryIds,
                                            availability: availability,
                                            options: [
                                              for (final category
                                                  in widget
                                                      .data
                                                      .catalog
                                                      .categories)
                                                KezinSelectOption(
                                                  value: category.id,
                                                  label: category.name,
                                                ),
                                            ],
                                            onChanged:
                                                _controller.setCategories,
                                          ),
                                        ],
                                      ),
                                      PlaceFormSection(
                                        title: l10n.placeFormSectionTexts,
                                        children: [
                                          PlaceTextTrio(
                                            label: l10n.placeFormName,
                                            controllers: _controller.names,
                                            maxLength:
                                                PlaceFormRules.nameMaxLength,
                                            required: true,
                                            availability: availability,
                                            errorText:
                                                issues.textOf(
                                                  PlaceFormField.nameRu,
                                                  l10n,
                                                ) ??
                                                issues.textOf(
                                                  PlaceFormField.nameKk,
                                                  l10n,
                                                ) ??
                                                issues.textOf(
                                                  PlaceFormField.nameEn,
                                                  l10n,
                                                ),
                                          ),
                                          PlaceTextTrio(
                                            label:
                                                l10n.placeFormShortDescription,
                                            controllers:
                                                _controller.shortDescription,
                                            maxLength:
                                                PlaceFormRules.textMaxLength,
                                            area: true,
                                            helperText:
                                                l10n.placeFormTextHelper,
                                            availability: availability,
                                            errorText: issues.textOf(
                                              PlaceFormField.shortDescription,
                                              l10n,
                                            ),
                                          ),
                                          PlaceTextTrio(
                                            label: l10n.placeFormDescription,
                                            controllers:
                                                _controller.description,
                                            maxLength:
                                                PlaceFormRules.textMaxLength,
                                            area: true,
                                            availability: availability,
                                            errorText: issues.textOf(
                                              PlaceFormField.description,
                                              l10n,
                                            ),
                                          ),
                                          PlaceTextTrio(
                                            label: l10n.placeFormHowToGet,
                                            controllers: _controller.howToGet,
                                            maxLength:
                                                PlaceFormRules.textMaxLength,
                                            area: true,
                                            availability: availability,
                                            errorText: issues.textOf(
                                              PlaceFormField.howToGet,
                                              l10n,
                                            ),
                                          ),
                                          PlaceTextTrio(
                                            label: l10n.placeFormTips,
                                            controllers: _controller.tips,
                                            maxLength:
                                                PlaceFormRules.textMaxLength,
                                            area: true,
                                            availability: availability,
                                            errorText: issues.textOf(
                                              PlaceFormField.tips,
                                              l10n,
                                            ),
                                          ),
                                        ],
                                      ),
                                      PlaceFormSection(
                                        title: l10n.placeFormSectionLocation,
                                        children: [
                                          PlaceLocationField(
                                            controller: _controller,
                                            availability: availability,
                                            addressError: issues.textOf(
                                              PlaceFormField.address,
                                              l10n,
                                            ),
                                            pointError: issues.textOf(
                                              PlaceFormField.point,
                                              l10n,
                                            ),
                                          ),
                                        ],
                                      ),
                                      PlaceFormSection(
                                        title:
                                            _controller.kind == PlaceKind.venue
                                            ? l10n.placeFormSectionHours
                                            : l10n.placeFormSectionAccess,
                                        children: [
                                          if (_controller.kind ==
                                              PlaceKind.venue) ...[
                                            PlaceHoursEditor(
                                              controller: _controller,
                                              availability: availability,
                                              errorText: issues.textOf(
                                                PlaceFormField.openingHours,
                                                l10n,
                                              ),
                                            ),
                                            PlaceExceptionsEditor(
                                              controller: _controller,
                                              availability: availability,
                                              errorText: issues.textOf(
                                                PlaceFormField.hoursException,
                                                l10n,
                                              ),
                                            ),
                                          ] else
                                            PlaceAccessEditor(
                                              controller: _controller,
                                              availability: availability,
                                              seasonError: issues.textOf(
                                                PlaceFormField.season,
                                                l10n,
                                              ),
                                              entryError: issues.textOf(
                                                PlaceFormField.entryText,
                                                l10n,
                                              ),
                                            ),
                                        ],
                                      ),
                                      PlaceFormSection(
                                        title: l10n.placeFormSectionPhotos,
                                        children: [
                                          PlacePhotosEditor(
                                            controller: _controller,
                                            availability: availability,
                                            issues: issues,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (!readOnly)
                          PlaceFormActions(
                            save: save,
                            onSave: _save,
                            onCancel: widget.onClose,
                          ),
                      ],
                    ),
                  );
                },
              ),
        ),
      ),
    );
  }
}
