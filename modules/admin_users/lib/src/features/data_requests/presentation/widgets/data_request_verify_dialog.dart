import 'package:admin_users/src/common/domain/rules/admin_users_rules.dart';
import 'package:admin_users/src/common/presentation/blocs/user_mutation_bloc.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_failure_x.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/verify_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/presentation/blocs/data_request_verify_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which an Admin enters the six-digit code the person read
/// back (BRQ-13 A12, UX-DR4). The field takes digits only, a pasted code too
/// (spaces and dashes are dropped), and carries a screen-reader label. A
/// wrong code stays in the dialog as a message; a request the server
/// rejected or that expired closes it with the request, so the list shows
/// the new state. Completes with the verified request, or null.
abstract final class DataRequestVerifyDialog {
  static Future<DataRequest?> show(
    BuildContext context, {
    required DataRequest request,
  }) => KezinDialog.show<DataRequest>(
    context,
    builder: (_) => BlocProvider(
      create: (_) => sl<DataRequestVerifyBloc>(),
      child: DataRequestVerifyDialogContent(request: request),
    ),
  );
}

class DataRequestVerifyDialogContent extends StatefulWidget {
  const DataRequestVerifyDialogContent({required this.request, super.key});

  final DataRequest request;

  @override
  State<DataRequestVerifyDialogContent> createState() =>
      _DataRequestVerifyDialogContentState();
}

class _DataRequestVerifyDialogContentState
    extends State<DataRequestVerifyDialogContent> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _submit() => context.read<DataRequestVerifyBloc>().add(
    UserMutationSubmittedEvent(
      VerifyDataRequestParams(
        userId: widget.request.userId,
        requestId: widget.request.requestId,
        code: _code.text,
      ),
    ),
  );

  bool get _isDirty => _code.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<DataRequestVerifyBloc, UserMutationState<DataRequest>>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        final failure = state.failure;
        if (state.status is SuccessStateStatus) {
          Navigator.of(context, rootNavigator: true).pop(state.result);
        } else if (failure != null &&
            failure.usersErrorCode == 'ADMIN_DSR_VERIFICATION_EXPIRED') {
          Navigator.of(context, rootNavigator: true).pop();
        }
      },
      builder: (context, state) {
        final busy = state.status.isLoading;
        final failure = state.failure;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<DataRequest>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: l10n.dsrVerifyTitle,
            description: l10n.dsrVerifyDescription,
            primaryAction: KezinOverlayAction<DataRequest>(
              label: l10n.dsrVerifySubmit,
              closes: false,
              enabled: !busy,
              loading: busy,
              onPressed: _submit,
            ),
            secondaryAction: KezinOverlayAction<DataRequest>(
              label: l10n.dialogCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing16,
              children: [
                Semantics(
                  label: l10n.dsrCodeSemantics,
                  child: KezinTextField(
                    label: l10n.dsrCodeLabel,
                    controller: _code,
                    required: true,
                    autofocus: true,
                    helperText: l10n.dsrCodeHelper,
                    keyboardType: TextInputType.number,
                    maxLength: AdminUsersRules.codeLength,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(
                        AdminUsersRules.codeLength,
                      ),
                    ],
                    onSubmitted: (_) => busy ? null : _submit(),
                    availability: busy
                        ? KezinFieldAvailability.disabled
                        : KezinFieldAvailability.enabled,
                  ),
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
