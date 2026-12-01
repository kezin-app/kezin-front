import 'package:admin_users/src/common/presentation/blocs/user_mutation_bloc.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_failure_x.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/execute_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/presentation/blocs/data_request_execute_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The confirmation before "Export data" or "Execute deletion" runs. A
/// deletion says sign-in is blocked at once and erasure completes within 15
/// working days, with data tied to an open complaint or a legal hold kept
/// (BRQ-13 R8, A11, AC9). Completes with the executed request, or null.
abstract final class DataRequestExecuteDialog {
  static Future<DataRequest?> show(
    BuildContext context, {
    required DataRequest request,
  }) => KezinDialog.show<DataRequest>(
    context,
    builder: (_) => BlocProvider(
      create: (_) => sl<DataRequestExecuteBloc>(),
      child: DataRequestExecuteDialogContent(request: request),
    ),
  );
}

class DataRequestExecuteDialogContent extends StatelessWidget {
  const DataRequestExecuteDialogContent({required this.request, super.key});

  final DataRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final deletion = request.kind == DataRequestKind.deletion;
    return BlocConsumer<DataRequestExecuteBloc, UserMutationState<DataRequest>>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status is SuccessStateStatus) {
          Navigator.of(context, rootNavigator: true).pop(state.result);
        }
      },
      builder: (context, state) {
        final busy = state.status.isLoading;
        final failure = state.failure;
        return KezinDialog<DataRequest>(
          title: deletion
              ? l10n.dsrExecuteDeletionTitle
              : l10n.dsrExecuteExportTitle,
          description: deletion
              ? l10n.dsrExecuteDeletionDescription
              : l10n.dsrExecuteExportDescription,
          primaryAction: KezinOverlayAction<DataRequest>(
            label: deletion ? l10n.dsrExecuteDeletion : l10n.dsrExecuteExport,
            destructive: deletion,
            closes: false,
            enabled: !busy,
            loading: busy,
            onPressed: () => context.read<DataRequestExecuteBloc>().add(
              UserMutationSubmittedEvent(
                ExecuteDataRequestParams(
                  userId: request.userId,
                  requestId: request.requestId,
                ),
              ),
            ),
          ),
          secondaryAction: KezinOverlayAction<DataRequest>(
            label: l10n.dialogCancel,
            enabled: !busy,
          ),
          child: failure == null
              ? const SizedBox.shrink()
              : KezinBanner(
                  tone: KezinBannerTone.error,
                  title: l10n.failTitle,
                  message: failure.usersMessage(l10n),
                ),
        );
      },
    );
  }
}
