import 'package:admin_users/src/common/domain/rules/admin_users_rules.dart';
import 'package:admin_users/src/common/presentation/blocs/user_mutation_bloc.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_failure_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// A dialog that asks for a reason of 5 or more characters and sends
/// one request with it (BRQ-13 R6: every change is audited with a reason).
/// The dialog makes its own bloc, so it opens clean. A reason outside the
/// limits is refused in the form without a request; a failure stays in the
/// dialog as a banner; the dialog closes with the request's result when it
/// succeeds, or with null when it is cancelled.
abstract final class UserReasonDialog {
  static Future<T?> show<B extends UserMutationBloc<P, T>, P, T>(
    BuildContext context, {
    required String title,
    required String description,
    required String submitLabel,
    required P Function(String reason) params,
    bool destructive = false,
    int maxLength = AdminUsersRules.reasonMaxLength,
    Widget? note,
    bool Function()? isNoteChanged,
  }) => KezinDialog.show<T>(
    context,
    builder: (_) => BlocProvider<B>(
      create: (_) => sl<B>(),
      child: UserReasonDialogContent<B, P, T>(
        title: title,
        description: description,
        submitLabel: submitLabel,
        params: params,
        destructive: destructive,
        maxLength: maxLength,
        note: note,
        isNoteChanged: isNoteChanged,
      ),
    ),
  );
}

class UserReasonDialogContent<B extends UserMutationBloc<P, T>, P, T>
    extends StatefulWidget {
  const UserReasonDialogContent({
    required this.title,
    required this.description,
    required this.submitLabel,
    required this.params,
    required this.destructive,
    required this.maxLength,
    this.note,
    this.isNoteChanged,
    super.key,
  });

  final String title;
  final String description;
  final String submitLabel;
  final P Function(String reason) params;
  final bool destructive;
  final int maxLength;
  final Widget? note;

  /// Whether the input of [note] differs from what the dialog opened with.
  final bool Function()? isNoteChanged;

  @override
  State<UserReasonDialogContent<B, P, T>> createState() =>
      _UserReasonDialogContentState<B, P, T>();
}

class _UserReasonDialogContentState<B extends UserMutationBloc<P, T>, P, T>
    extends State<UserReasonDialogContent<B, P, T>> {
  final _reason = TextEditingController();
  bool _invalid = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit() {
    final invalid = !AdminUsersRules.isValidReason(
      _reason.text,
      max: widget.maxLength,
    );
    setState(() => _invalid = invalid);
    if (invalid) return;
    context.read<B>().add(
      UserMutationSubmittedEvent<P>(widget.params(_reason.text.trim())),
    );
  }

  bool get _isDirty =>
      _reason.text.trim().isNotEmpty || (widget.isNoteChanged?.call() ?? false);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<B, UserMutationState<T>>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status is SuccessStateStatus) {
          Navigator.of(context, rootNavigator: true).pop(state.result);
        }
      },
      builder: (context, state) {
        final busy = state.status.isLoading;
        final failure = state.failure;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<T>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: widget.title,
            description: widget.description,
            primaryAction: KezinOverlayAction<T>(
              label: widget.submitLabel,
              destructive: widget.destructive,
              closes: false,
              enabled: !busy,
              loading: busy,
              onPressed: _submit,
            ),
            secondaryAction: KezinOverlayAction<T>(
              label: l10n.dialogCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing16,
              children: [
                ?widget.note,
                KezinTextArea(
                  label: l10n.reasonLabel,
                  controller: _reason,
                  required: true,
                  helperText: l10n.reasonHelper(widget.maxLength),
                  errorText: _invalid
                      ? l10n.reasonError(widget.maxLength)
                      : null,
                  maxLength: widget.maxLength,
                  availability: busy
                      ? KezinFieldAvailability.disabled
                      : KezinFieldAvailability.enabled,
                ),
                if (failure != null)
                  KezinBanner(
                    tone: KezinBannerTone.error,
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
