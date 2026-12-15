import 'package:admin_users/src/common/domain/rules/admin_users_rules.dart';
import 'package:admin_users/src/common/presentation/blocs/user_mutation_bloc.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_context_x.dart';
import 'package:admin_users/src/common/presentation/extensions/admin_users_failure_x.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/create_data_request_params.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';
import 'package:admin_users/src/features/data_requests/presentation/blocs/data_request_create_bloc.dart';
import 'package:admin_users/src/features/data_requests/presentation/extensions/data_request_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which an Admin registers an export or deletion request the
/// person made outside the app; the server then texts a code to the
/// registered phone (BRQ-13 S3 step 3, A12). Completes with the new request,
/// or null when cancelled.
abstract final class DataRequestCreateDialog {
  static Future<DataRequest?> show(
    BuildContext context, {
    required String userId,
  }) => KezinDialog.show<DataRequest>(
    context,
    builder: (_) => BlocProvider(
      create: (_) => sl<DataRequestCreateBloc>(),
      child: DataRequestCreateDialogContent(userId: userId),
    ),
  );
}

class DataRequestCreateDialogContent extends StatefulWidget {
  const DataRequestCreateDialogContent({required this.userId, super.key});

  final String userId;

  @override
  State<DataRequestCreateDialogContent> createState() =>
      _DataRequestCreateDialogContentState();
}

class _DataRequestCreateDialogContentState
    extends State<DataRequestCreateDialogContent> {
  final _note = TextEditingController();
  DataRequestKind _kind = DataRequestKind.export;
  DataRequestChannel _channel = DataRequestChannel.email;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _submit() => context.read<DataRequestCreateBloc>().add(
    UserMutationSubmittedEvent(
      CreateDataRequestParams(
        userId: widget.userId,
        kind: _kind,
        channel: _channel,
        note: _note.text,
      ),
    ),
  );

  bool get _isDirty =>
      _kind != DataRequestKind.export ||
      _channel != DataRequestChannel.email ||
      _note.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<DataRequestCreateBloc, UserMutationState<DataRequest>>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status is SuccessStateStatus) {
          Navigator.of(context, rootNavigator: true).pop(state.result);
        }
      },
      builder: (context, state) {
        final busy = state.status.isLoading;
        final failure = state.failure;
        final availability = busy
            ? KezinFieldAvailability.disabled
            : KezinFieldAvailability.enabled;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<DataRequest>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: l10n.dsrCreateTitle,
            description: l10n.dsrCreateDescription,
            primaryAction: KezinOverlayAction<DataRequest>(
              label: l10n.dsrCreateSubmit,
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
                KezinRadioGroup<DataRequestKind>(
                  groupValue: _kind,
                  semanticLabel: l10n.dsrKindLabel,
                  onChanged: (value) {
                    if (!busy) setState(() => _kind = value);
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: KezinSpacing.spacing8,
                    children: [
                      for (final kind in DataRequestKind.values)
                        KezinRadio<DataRequestKind>(
                          value: kind,
                          label: kind.label(l10n),
                          availability: availability,
                        ),
                    ],
                  ),
                ),
                KezinSelectField<DataRequestChannel>(
                  label: l10n.dsrChannelLabel,
                  options: [
                    for (final channel in DataRequestChannel.values)
                      KezinSelectOption(
                        value: channel,
                        label: channel.label(l10n),
                      ),
                  ],
                  value: _channel,
                  required: true,
                  onChanged: busy
                      ? null
                      : (value) {
                          if (value != null) setState(() => _channel = value);
                        },
                ),
                KezinTextArea(
                  label: l10n.dsrNoteLabel,
                  controller: _note,
                  maxLength: AdminUsersRules.noteMaxLength,
                  availability: availability,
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
