import 'package:admin_moderation/src/common/domain/entities/case_registration.dart';
import 'package:admin_moderation/src/common/domain/entities/report_target_type.dart';
import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/common/presentation/extensions/report_labels_x.dart';
import 'package:admin_moderation/src/features/queue/presentation/blocs/case_registration/case_registration_bloc.dart';
import 'package:admin_moderation/src/features/queue/presentation/extensions/registration_failure_text_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which a moderator registers a guest's e-mail complaint or a
/// case staff found themselves (BRQ-13 4.3, §5; D-21; Q-ADMIN-REPORTS-1).
/// It stays open on a failure and writes the server's error on its field;
/// it completes with the registered case, or with null when cancelled.
abstract final class CaseRegistrationDialog {
  static Future<RegisteredCase?> show(BuildContext context) =>
      KezinDialog.show<RegisteredCase>(
        context,
        builder: (_) => BlocProvider(
          create: (_) => sl<CaseRegistrationBloc>(),
          child: const CaseRegistrationDialogContent(),
        ),
      );
}

/// What a field of the form is refused for.
enum RegistrationFieldError {
  email,
  receivedAt,
  targetId,
  targetNotFound,
  category,
  description,
}

class CaseRegistrationDialogContent extends StatefulWidget {
  const CaseRegistrationDialogContent({super.key});

  @override
  State<CaseRegistrationDialogContent> createState() =>
      _CaseRegistrationDialogContentState();
}

class _CaseRegistrationDialogContentState
    extends State<CaseRegistrationDialogContent> {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _uuidPattern = RegExp(
    '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
    r'[0-9a-fA-F]{12}$',
  );

  final _email = TextEditingController();
  final _targetId = TextEditingController();
  final _description = TextEditingController();
  final _now = DateTime.now();
  final _timeFocus = FocusNode();

  CaseRegistrationKind _kind = CaseRegistrationKind.guestComplaint;
  late DateTime? _receivedDate = DateUtils.dateOnly(_now);
  late TimeOfDay? _receivedTime = TimeOfDay.fromDateTime(_now);
  ReportTargetType _targetType = ReportTargetType.event;
  String? _category;
  bool _submitted = false;
  bool _targetNotFound = false;
  bool _categoryRefused = false;
  bool _targetIdRefused = false;
  String? _failureMessage;

  bool get _isGuest => _kind == CaseRegistrationKind.guestComplaint;
  bool get _needsTarget => _targetType != ReportTargetType.platform;

  @override
  void dispose() {
    _timeFocus.dispose();
    _email.dispose();
    _targetId.dispose();
    _description.dispose();
    super.dispose();
  }

  /// Null while the fields hold no date or no time.
  DateTime? get _receivedAt {
    final date = _receivedDate;
    final time = _receivedTime;
    return date == null || time == null
        ? null
        : DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Set<RegistrationFieldError> get _errors {
    final description = _description.text.trim().length;
    return {
      if (_isGuest && !_emailPattern.hasMatch(_email.text.trim()))
        RegistrationFieldError.email,
      if (_isGuest && (_receivedAt?.isAfter(DateTime.now()) ?? true))
        RegistrationFieldError.receivedAt,
      if (_needsTarget && !_uuidPattern.hasMatch(_targetId.text.trim()))
        RegistrationFieldError.targetId,
      if (_category == null || _categoryRefused)
        RegistrationFieldError.category,
      if (description < CaseRegistrationRules.descriptionMinLength ||
          description > CaseRegistrationRules.descriptionMaxLength)
        RegistrationFieldError.description,
      if (_targetNotFound) RegistrationFieldError.targetNotFound,
      if (_targetIdRefused) RegistrationFieldError.targetId,
    };
  }

  void _submit() {
    setState(() {
      _submitted = true;
      _failureMessage = null;
    });
    if (_errors.isNotEmpty) return;
    context.read<CaseRegistrationBloc>().add(
      CaseRegistrationSubmittedEvent(
        CaseRegistration(
          kind: _kind,
          reporterEmail: _isGuest ? _email.text : null,
          receivedAt: _isGuest ? _receivedAt?.toUtc() : null,
          targetType: _targetType,
          targetId: _needsTarget ? _targetId.text : null,
          categoryCode: _category,
          description: _description.text,
        ),
      ),
    );
  }

  void _onResult(BuildContext context, CaseRegistrationState state) {
    final failure = state.failure;
    if (failure == null) {
      final registered = state.registered;
      if (registered != null && state.status is SuccessStateStatus) {
        Navigator.of(context, rootNavigator: true).pop(registered);
      }
      return;
    }
    final l10n = context.l10n;
    setState(() {
      _targetNotFound = failure.isRegistrationTargetNotFound;
      _categoryRefused = failure.isRegistrationCategoryNotAllowed;
      _targetIdRefused = failure.isRegistrationTargetIdRequired;
      _failureMessage = _targetNotFound || _categoryRefused || _targetIdRefused
          ? null
          : failure.registrationMessage(l10n);
    });
  }

  bool get _isDirty =>
      _email.text.trim().isNotEmpty ||
      _targetId.text.trim().isNotEmpty ||
      _description.text.trim().isNotEmpty ||
      _category != null ||
      _kind != CaseRegistrationKind.guestComplaint ||
      _targetType != ReportTargetType.event ||
      _receivedDate != DateUtils.dateOnly(_now) ||
      _receivedTime != TimeOfDay.fromDateTime(_now);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<CaseRegistrationBloc, CaseRegistrationState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onResult,
      builder: (context, state) {
        final busy = state.status.isLoading;
        final availability = busy
            ? KezinFieldAvailability.disabled
            : KezinFieldAvailability.enabled;
        final errors = _submitted ? _errors : const <RegistrationFieldError>{};
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<RegisteredCase>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: l10n.registerCaseTitle,
            description: l10n.registerCaseDescription,
            primaryAction: KezinOverlayAction<RegisteredCase>(
              label: l10n.registerCaseSubmit,
              closes: false,
              enabled: !busy,
              loading: busy,
              onPressed: _submit,
            ),
            secondaryAction: KezinOverlayAction<RegisteredCase>(
              label: l10n.caseActionCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing16,
              children: [
                if (_failureMessage case final message?)
                  KezinBanner(
                    tone: KezinBannerTone.error,
                    title: l10n.registerCaseErrorTitle,
                    message: message,
                  ),
                KezinRadioGroup<CaseRegistrationKind>(
                  groupValue: _kind,
                  semanticLabel: l10n.registerCaseKindGroup,
                  onChanged: (value) {
                    if (!busy) {
                      setState(() {
                        _kind = value;
                        _failureMessage = null;
                      });
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      KezinRadio<CaseRegistrationKind>(
                        value: CaseRegistrationKind.guestComplaint,
                        label: l10n.registerCaseKindGuest,
                        description: l10n.registerCaseKindGuestHint,
                        availability: availability,
                      ),
                      KezinRadio<CaseRegistrationKind>(
                        value: CaseRegistrationKind.staffReport,
                        label: l10n.registerCaseKindStaff,
                        description: l10n.registerCaseKindStaffHint,
                        availability: availability,
                      ),
                    ],
                  ),
                ),
                if (_isGuest) ...[
                  KezinTextField(
                    label: l10n.registerCaseEmailLabel,
                    controller: _email,
                    required: true,
                    helperText: l10n.registerCaseEmailHelper,
                    errorText: errors.contains(RegistrationFieldError.email)
                        ? l10n.registerCaseErrorEmail
                        : null,
                    keyboardType: TextInputType.emailAddress,
                    maxLength: CaseRegistrationRules.emailMaxLength,
                    availability: availability,
                  ),
                  KezinDateField(
                    label: l10n.registerCaseReceivedDateLabel,
                    value: _receivedDate,
                    firstDate: DateTime(_now.year - 1),
                    lastDate: DateUtils.dateOnly(_now),
                    confirmLabel: l10n.registerCaseConfirm,
                    required: true,
                    helperText: l10n.registerCaseReceivedHelper,
                    errorText:
                        errors.contains(RegistrationFieldError.receivedAt)
                        ? _receivedAt == null
                              ? l10n.moderationErrorDateTimeRequired
                              : l10n.registerCaseErrorReceivedAt
                        : null,
                    onChanged: (value) => setState(() => _receivedDate = value),
                    onCompleted: _timeFocus.requestFocus,
                    availability: availability,
                  ),
                  KezinTimeField(
                    label: l10n.registerCaseReceivedTimeLabel,
                    value: _receivedTime,
                    confirmLabel: l10n.registerCaseConfirm,
                    required: true,
                    onChanged: (value) => setState(() => _receivedTime = value),
                    focusNode: _timeFocus,
                    availability: availability,
                  ),
                ] else
                  KezinBanner(title: l10n.registerCaseStaffNote),
                KezinSelectField<ReportTargetType>(
                  label: l10n.registerCaseTargetTypeLabel,
                  options: [
                    for (final type in ReportTargetType.values)
                      KezinSelectOption(value: type, label: type.label(l10n)),
                  ],
                  value: _targetType,
                  required: true,
                  onChanged: busy
                      ? null
                      : (value) => setState(() {
                          if (value != null) _targetType = value;
                          _targetNotFound = false;
                          _targetIdRefused = false;
                        }),
                  availability: availability,
                ),
                if (_needsTarget)
                  KezinTextField(
                    label: l10n.registerCaseTargetIdLabel,
                    controller: _targetId,
                    required: true,
                    helperText: l10n.registerCaseTargetIdHelper,
                    errorText:
                        errors.contains(RegistrationFieldError.targetNotFound)
                        ? l10n.registerCaseErrorTargetNotFound
                        : errors.contains(RegistrationFieldError.targetId)
                        ? l10n.registerCaseErrorTargetId
                        : null,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F-]')),
                    ],
                    availability: availability,
                    onChanged: (_) {
                      if (_targetNotFound || _targetIdRefused) {
                        setState(() {
                          _targetNotFound = false;
                          _targetIdRefused = false;
                        });
                      }
                    },
                  ),
                KezinSelectField<String>(
                  label: l10n.registerCaseCategoryLabel,
                  placeholder: l10n.registerCaseCategoryPlaceholder,
                  options: [
                    for (var i = 1; i <= 17; i++)
                      KezinSelectOption(
                        value: 'R$i',
                        label: reportCategoryLabel(l10n, 'r$i'),
                      ),
                  ],
                  value: _category,
                  required: true,
                  helperText: l10n.registerCaseCategoryHelper,
                  errorText: errors.contains(RegistrationFieldError.category)
                      ? (_categoryRefused
                            ? l10n.registerCaseErrorCategoryNotAllowed
                            : l10n.registerCaseErrorCategory)
                      : null,
                  onChanged: busy
                      ? null
                      : (value) => setState(() {
                          _category = value;
                          _categoryRefused = false;
                        }),
                  availability: availability,
                ),
                KezinTextArea(
                  label: l10n.registerCaseDescriptionLabel,
                  controller: _description,
                  required: true,
                  helperText: l10n.registerCaseDescriptionHelper,
                  errorText: errors.contains(RegistrationFieldError.description)
                      ? l10n.registerCaseErrorDescription(
                          CaseRegistrationRules.descriptionMinLength,
                          CaseRegistrationRules.descriptionMaxLength,
                        )
                      : null,
                  maxLength: CaseRegistrationRules.descriptionMaxLength,
                  availability: availability,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
