import 'package:admin_users/src/common/presentation/blocs/user_mutation_bloc.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_failure_x.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/create_staff_account_params.dart';
import 'package:admin_users/src/features/staff_accounts/domain/entities/staff_account.dart';
import 'package:admin_users/src/features/staff_accounts/domain/failures/staff_account_input_failure.dart';
import 'package:admin_users/src/features/staff_accounts/presentation/blocs/staff_account_create_bloc.dart';
import 'package:admin_users/src/features/staff_accounts/presentation/extensions/staff_account_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/admin_navigation.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which the super admin creates a staff account (BRQ-13 4.3,
/// A17, R11): e-mail, name, role and, for the super admin role only, the
/// "Emergency admin account" checkbox. Completes with the new account and its
/// setup link, or null when cancelled.
abstract final class StaffAccountCreateDialog {
  static Future<StaffAccountCreated?> show(BuildContext context) =>
      DsDialog.show<StaffAccountCreated>(
        context,
        builder: (_) => BlocProvider(
          create: (_) => sl<StaffAccountCreateBloc>(),
          child: const StaffAccountCreateDialogContent(),
        ),
      );
}

class StaffAccountCreateDialogContent extends StatefulWidget {
  const StaffAccountCreateDialogContent({super.key});

  @override
  State<StaffAccountCreateDialogContent> createState() =>
      _StaffAccountCreateDialogContentState();
}

class _StaffAccountCreateDialogContentState
    extends State<StaffAccountCreateDialogContent> {
  final _email = TextEditingController();
  final _name = TextEditingController();
  AdminStaffRole _role = AdminStaffRole.moderator;
  bool _emergency = false;

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    super.dispose();
  }

  void _submit() => context.read<StaffAccountCreateBloc>().add(
    UserMutationSubmittedEvent(
      CreateStaffAccountParams(
        email: _email.text,
        displayName: _name.text,
        role: _role,
        isEmergency: _emergency,
      ),
    ),
  );

  bool get _isDirty =>
      _role != AdminStaffRole.moderator ||
      _emergency ||
      _email.text.trim().isNotEmpty ||
      _name.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<
      StaffAccountCreateBloc,
      UserMutationState<StaffAccountCreated>
    >(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status is SuccessStateStatus) {
          Navigator.of(context, rootNavigator: true).pop(state.result);
        }
      },
      builder: (context, state) {
        final busy = state.status.isLoading;
        final failure = state.failure;
        final input = failure is StaffAccountInputFailure ? failure : null;
        final availability = busy
            ? DsFieldAvailability.disabled
            : DsFieldAvailability.enabled;
        final canBeEmergency = _role == AdminStaffRole.superAdmin;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: DsDialog<StaffAccountCreated>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: l10n.staffCreateTitle,
            description: l10n.staffCreateDescription,
            primaryAction: DsOverlayAction<StaffAccountCreated>(
              label: l10n.staffCreateSubmit,
              closes: false,
              enabled: !busy,
              loading: busy,
              onPressed: _submit,
            ),
            secondaryAction: DsOverlayAction<StaffAccountCreated>(
              label: l10n.dialogCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: DsSpacing.spacing16,
              children: [
                DsTextField(
                  label: l10n.staffEmailLabel,
                  controller: _email,
                  required: true,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  maxLength: 254,
                  errorText: (input?.invalidEmail ?? false)
                      ? l10n.staffEmailInvalid
                      : null,
                  availability: availability,
                ),
                DsTextField(
                  label: l10n.staffNameLabel,
                  controller: _name,
                  required: true,
                  helperText: l10n.staffNameHelper,
                  errorText: (input?.invalidName ?? false)
                      ? l10n.staffNameInvalid
                      : null,
                  availability: availability,
                ),
                DsSelectField<AdminStaffRole>(
                  label: l10n.staffRoleLabel,
                  options: [
                    for (final role in AdminStaffRole.values)
                      DsSelectOption(value: role, label: role.label(l10n)),
                  ],
                  value: _role,
                  required: true,
                  onChanged: busy
                      ? null
                      : (value) {
                          if (value == null) return;
                          setState(() {
                            _role = value;
                            if (value != AdminStaffRole.superAdmin) {
                              _emergency = false;
                            }
                          });
                        },
                ),
                DsCheckbox(
                  selection: _emergency
                      ? DsCheckboxSelection.checked
                      : DsCheckboxSelection.unchecked,
                  label: l10n.staffEmergencyLabel,
                  description: l10n.staffEmergencyDescription,
                  availability: busy || !canBeEmergency
                      ? DsFieldAvailability.disabled
                      : DsFieldAvailability.enabled,
                  onChanged: (value) => setState(() => _emergency = value),
                ),
                if (failure != null && input == null)
                  DsBanner(
                    tone: DsBannerTone.error,
                    title: l10n.failTitle,
                    message: failure.usersMessage(l10n),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
