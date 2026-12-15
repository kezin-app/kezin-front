import 'dart:async';

import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/features/incidents/domain/entities/incident.dart';
import 'package:admin_compliance/src/features/incidents/presentation/blocs/register_incident/register_incident_bloc.dart';
import 'package:admin_compliance/src/features/incidents/presentation/extensions/incident_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which an admin registers a security incident (BRQ-13 S5
/// steps 1-2, R10, A14, AC11): discovery time, description, systems, data
/// categories and the approximate number of people. The fields are checked
/// before any request; the server's error (a discovery time in the future)
/// is written in the dialog. It completes with the incident the server
/// opened, whose authority deadline is the server's, or with null.
abstract final class IncidentRegisterDialog {
  static Future<Incident?> show(BuildContext context) async {
    final bloc = sl<RegisterIncidentBloc>();
    try {
      return await KezinDialog.show<Incident>(
        context,
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: const IncidentRegisterDialogContent(),
        ),
      );
    } finally {
      unawaited(bloc.close());
    }
  }
}

enum _Field {
  title,
  description,
  discovered,
  responsible,
  systems,
  categories,
  subjects,
  consequences,
}

class IncidentRegisterDialogContent extends StatefulWidget {
  const IncidentRegisterDialogContent({super.key});

  @override
  State<IncidentRegisterDialogContent> createState() =>
      _IncidentRegisterDialogContentState();
}

class _IncidentRegisterDialogContentState
    extends State<IncidentRegisterDialogContent> {
  final _now = DateTime.now();
  final _timeFocus = FocusNode();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _responsible = TextEditingController();
  final _systems = TextEditingController();
  final _categories = TextEditingController();
  final _subjects = TextEditingController();
  final _consequences = TextEditingController();
  late DateTime? _date = DateUtils.dateOnly(_now);
  late TimeOfDay? _time = TimeOfDay.fromDateTime(_now);
  Set<_Field> _errors = {};
  String? _failureMessage;

  @override
  void dispose() {
    _timeFocus.dispose();
    _title.dispose();
    _description.dispose();
    _responsible.dispose();
    _systems.dispose();
    _categories.dispose();
    _subjects.dispose();
    _consequences.dispose();
    super.dispose();
  }

  static List<String> _list(String text) => [
    for (final part in text.split(','))
      if (part.trim().isNotEmpty) part.trim(),
  ];

  /// Null while the fields hold no date or no time.
  DateTime? get _discoveredAt {
    final date = _date;
    final time = _time;
    return date == null || time == null
        ? null
        : DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  void _submit() {
    final title = _title.text.trim().length;
    final description = _description.text.trim().length;
    final responsible = _responsible.text.trim().length;
    final systems = _list(_systems.text);
    final categories = _list(_categories.text);
    final subjectsText = _subjects.text.trim();
    final subjects = int.tryParse(subjectsText);
    final consequences = _consequences.text.trim().length;
    final discoveredAt = _discoveredAt;
    final errors = <_Field>{
      if (title < IncidentRules.titleMin || title > IncidentRules.titleMax)
        _Field.title,
      if (description < IncidentRules.descriptionMin ||
          description > IncidentRules.descriptionMax)
        _Field.description,
      if (responsible < IncidentRules.responsibleMin ||
          responsible > IncidentRules.responsibleMax)
        _Field.responsible,
      if (systems.isEmpty ||
          systems.any((item) => item.length > IncidentRules.itemMax))
        _Field.systems,
      if (categories.any((item) => item.length > IncidentRules.itemMax))
        _Field.categories,
      if (subjectsText.isNotEmpty && (subjects == null || subjects < 0))
        _Field.subjects,
      if (consequences > IncidentRules.consequencesMax) _Field.consequences,
      if (discoveredAt == null || discoveredAt.isAfter(DateTime.now()))
        _Field.discovered,
    };
    setState(() {
      _errors = errors;
      _failureMessage = null;
    });
    if (errors.isNotEmpty || discoveredAt == null) return;
    context.read<RegisterIncidentBloc>().add(
      RegisterIncidentSubmittedEvent(
        RegisterIncidentRequest(
          title: _title.text,
          description: _description.text,
          discoveredAt: discoveredAt,
          responsiblePerson: _responsible.text,
          systems: systems,
          dataCategories: categories,
          subjectsCountEstimate: subjectsText.isEmpty ? null : subjects,
          consequences: _consequences.text,
        ),
      ),
    );
  }

  void _onResult(BuildContext context, RegisterIncidentState state) {
    final failure = state.failure;
    final saved = state.saved;
    if (failure == null) {
      if (saved != null) Navigator.of(context, rootNavigator: true).pop(saved);
      return;
    }
    setState(() => _failureMessage = failure.incidentMessage(context.l10n));
  }

  bool get _isDirty =>
      _title.text.trim().isNotEmpty ||
      _description.text.trim().isNotEmpty ||
      _responsible.text.trim().isNotEmpty ||
      _systems.text.trim().isNotEmpty ||
      _categories.text.trim().isNotEmpty ||
      _subjects.text.trim().isNotEmpty ||
      _consequences.text.trim().isNotEmpty ||
      _date != DateUtils.dateOnly(_now) ||
      _time != TimeOfDay.fromDateTime(_now);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<RegisterIncidentBloc, RegisterIncidentState>(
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
            title: l10n.incidentRegisterTitle,
            description: l10n.incidentRegisterDescription,
            length: KezinDialogLength.long,
            primaryAction: KezinOverlayAction<Incident>(
              label: l10n.incidentRegisterSubmit,
              closes: false,
              enabled: !busy,
              loading: busy,
              onPressed: _submit,
            ),
            secondaryAction: KezinOverlayAction<Incident>(
              label: l10n.incidentRegisterCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing16,
              children: [
                KezinTextField(
                  label: l10n.incidentFieldTitle,
                  controller: _title,
                  required: true,
                  helperText: l10n.incidentFieldTitleHelper,
                  errorText: _errors.contains(_Field.title)
                      ? l10n.incidentFieldErrorTitle
                      : null,
                  maxLength: IncidentRules.titleMax,
                  availability: availability,
                ),
                KezinTextArea(
                  label: l10n.incidentFieldDescription,
                  controller: _description,
                  required: true,
                  helperText: l10n.incidentFieldDescriptionHelper,
                  errorText: _errors.contains(_Field.description)
                      ? l10n.incidentFieldErrorDescription
                      : null,
                  maxLength: IncidentRules.descriptionMax,
                  availability: availability,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: KezinSpacing.spacing16,
                  children: [
                    Expanded(
                      child: KezinDateField(
                        label: l10n.incidentFieldDiscoveredDate,
                        value: _date,
                        firstDate: DateTime(_now.year - 2),
                        lastDate: DateUtils.dateOnly(_now),
                        confirmLabel: l10n.incidentRegisterConfirm,
                        required: true,
                        errorText: _errors.contains(_Field.discovered)
                            ? _discoveredAt == null
                                  ? l10n.incidentErrorDateTimeRequired
                                  : l10n.incidentFieldErrorDiscovered
                            : null,
                        onChanged: (value) => setState(() => _date = value),
                        onCompleted: _timeFocus.requestFocus,
                        availability: availability,
                      ),
                    ),
                    Expanded(
                      child: KezinTimeField(
                        label: l10n.incidentFieldDiscoveredTime,
                        value: _time,
                        confirmLabel: l10n.incidentRegisterConfirm,
                        required: true,
                        onChanged: (value) => setState(() => _time = value),
                        focusNode: _timeFocus,
                        availability: availability,
                      ),
                    ),
                  ],
                ),
                KezinTextField(
                  label: l10n.incidentFieldResponsible,
                  controller: _responsible,
                  required: true,
                  errorText: _errors.contains(_Field.responsible)
                      ? l10n.incidentFieldErrorResponsible
                      : null,
                  maxLength: IncidentRules.responsibleMax,
                  availability: availability,
                ),
                KezinTextField(
                  label: l10n.incidentFieldSystems,
                  controller: _systems,
                  required: true,
                  helperText: l10n.incidentFieldSystemsHelper,
                  errorText: _errors.contains(_Field.systems)
                      ? l10n.incidentFieldErrorSystems
                      : null,
                  availability: availability,
                ),
                KezinTextField(
                  label: l10n.incidentFieldCategories,
                  controller: _categories,
                  helperText: l10n.incidentFieldCategoriesHelper,
                  errorText: _errors.contains(_Field.categories)
                      ? l10n.incidentFieldErrorCategories
                      : null,
                  availability: availability,
                ),
                KezinTextField(
                  label: l10n.incidentFieldSubjects,
                  controller: _subjects,
                  helperText: l10n.incidentFieldSubjectsHelper,
                  errorText: _errors.contains(_Field.subjects)
                      ? l10n.incidentFieldErrorSubjects
                      : null,
                  keyboardType: TextInputType.number,
                  availability: availability,
                ),
                KezinTextArea(
                  label: l10n.incidentFieldConsequences,
                  controller: _consequences,
                  errorText: _errors.contains(_Field.consequences)
                      ? l10n.incidentFieldErrorConsequences
                      : null,
                  maxLength: IncidentRules.consequencesMax,
                  availability: availability,
                ),
                if (_failureMessage != null)
                  KezinBanner(
                    tone: KezinBannerTone.error,
                    title: l10n.incidentErrorTitle,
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
