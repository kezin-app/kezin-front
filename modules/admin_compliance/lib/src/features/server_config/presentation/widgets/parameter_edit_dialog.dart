import 'package:admin_compliance/src/common/presentation/blocs/submit/submit_bloc.dart';
import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/features/server_config/domain/entities/server_parameter.dart';
import 'package:admin_compliance/src/features/server_config/presentation/blocs/server_config_actions/parameter_save_bloc.dart';
import 'package:admin_compliance/src/features/server_config/presentation/extensions/server_config_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog that changes the value of a server parameter (BRQ-04 A14;
/// BRQ-13 R6): the new value and the reason, which the action log keeps. It
/// stays open on a failure and writes the server's message in it; it
/// completes with true when the value is saved. Needs the
/// [ParameterSaveBloc] of the screen.
abstract final class ParameterEditDialog {
  static Future<bool> show(
    BuildContext context, {
    required ServerParameter parameter,
  }) async {
    final bloc = context.read<ParameterSaveBloc>()
      ..add(const SubmitResetEvent());
    final done = await DsDialog.show<bool>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: ParameterEditDialogContent(parameter: parameter),
      ),
    );
    return done ?? false;
  }
}

class ParameterEditDialogContent extends StatefulWidget {
  const ParameterEditDialogContent({required this.parameter, super.key});

  final ServerParameter parameter;

  @override
  State<ParameterEditDialogContent> createState() =>
      _ParameterEditDialogContentState();
}

class _ParameterEditDialogContentState
    extends State<ParameterEditDialogContent> {
  late bool _enabled = widget.parameter.boolValue ?? false;
  late final _number = TextEditingController(
    text: '${widget.parameter.intValue ?? 0}',
  );
  final _reason = TextEditingController();
  bool _invalid = false;

  @override
  void dispose() {
    _number.dispose();
    _reason.dispose();
    super.dispose();
  }

  bool get _isBool => widget.parameter.type == ParameterType.boolean;

  int? get _int => int.tryParse(_number.text.trim());

  bool get _badReason {
    final length = _reason.text.trim().length;
    return length < ServerConfigRules.reasonMinLength ||
        length > ServerConfigRules.reasonMaxLength;
  }

  void _submit() {
    final invalid = _badReason || (!_isBool && _int == null);
    setState(() => _invalid = invalid);
    if (invalid) return;
    context.read<ParameterSaveBloc>().add(
      SubmitRequestedEvent(
        ParameterEdit(
          key: widget.parameter.key,
          type: widget.parameter.type,
          boolValue: _isBool ? _enabled : null,
          intValue: _isBool ? null : _int,
          reason: _reason.text,
        ),
      ),
    );
  }

  bool get _isDirty =>
      (_isBool
          ? _enabled != (widget.parameter.boolValue ?? false)
          : _number.text.trim() != '${widget.parameter.intValue ?? 0}') ||
      _reason.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<ParameterSaveBloc, SubmitState<ServerParameter>>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.result != null) {
          Navigator.of(context, rootNavigator: true).pop(true);
        }
      },
      builder: (context, state) {
        final busy = state.status.isLoading;
        final failure = state.failure;
        final availability = busy
            ? DsFieldAvailability.disabled
            : DsFieldAvailability.enabled;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: DsDialog<bool>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: l10n.parameterDialogTitle(widget.parameter.key),
            description: widget.parameter.description,
            tone: DsOverlayTone.warning,
            primaryAction: DsOverlayAction<bool>(
              label: l10n.parameterSave,
              closes: false,
              enabled: !busy,
              loading: busy,
              onPressed: _submit,
            ),
            secondaryAction: DsOverlayAction<bool>(
              label: l10n.legalCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: DsSpacing.spacing16,
              children: [
                if (_isBool)
                  DsCheckbox(
                    selection: _enabled
                        ? DsCheckboxSelection.checked
                        : DsCheckboxSelection.unchecked,
                    label: l10n.parameterEnabled,
                    onChanged: (value) => setState(() => _enabled = value),
                  )
                else
                  DsTextField(
                    label: l10n.parameterValue,
                    controller: _number,
                    errorText: _invalid && _int == null
                        ? l10n.parameterNumberError
                        : null,
                    availability: availability,
                  ),
                DsTextArea(
                  label: l10n.parameterReason,
                  controller: _reason,
                  helperText: l10n.parameterReasonHelper,
                  maxLength: ServerConfigRules.reasonMaxLength,
                  errorText: _invalid && _badReason
                      ? l10n.parameterReasonError
                      : null,
                  availability: availability,
                ),
                if (failure != null)
                  DsBanner(
                    tone: DsBannerTone.error,
                    title: l10n.legalErrorTitle,
                    message: failure.serverConfigMessage(l10n),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
