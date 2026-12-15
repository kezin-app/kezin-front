import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_archive/stop_word_archive_bloc.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_mutation_state.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/extensions/stop_word_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which a moderator removes a stop word from screening with a
/// required reason of 5 to 1000 characters (BRQ-04 A15, R11). The removal is
/// audited and cannot be edited (BRQ-13 R6). It stays open on a failure; it
/// closes when the term is removed (completes with true) or when it was
/// removed meanwhile (completes with false, so the list reloads). Needs the
/// [StopWordArchiveBloc] of the screen.
abstract final class StopWordArchiveDialog {
  static Future<bool> show(
    BuildContext context, {
    required StopWord word,
  }) async {
    final bloc = context.read<StopWordArchiveBloc>()
      ..add(const StopWordArchiveResetEvent());
    final done = await KezinDialog.show<bool>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: StopWordArchiveDialogContent(word: word),
      ),
    );
    return done ?? false;
  }
}

class StopWordArchiveDialogContent extends StatefulWidget {
  const StopWordArchiveDialogContent({required this.word, super.key});

  final StopWord word;

  @override
  State<StopWordArchiveDialogContent> createState() =>
      _StopWordArchiveDialogContentState();
}

class _StopWordArchiveDialogContentState
    extends State<StopWordArchiveDialogContent> {
  final _reason = TextEditingController();
  bool _reasonInvalid = false;
  String? _failureMessage;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit() {
    final length = _reason.text.trim().length;
    final invalid =
        length < StopWordRules.reasonMinLength ||
        length > StopWordRules.reasonMaxLength;
    setState(() {
      _reasonInvalid = invalid;
      _failureMessage = null;
    });
    if (invalid) return;
    context.read<StopWordArchiveBloc>().add(
      StopWordArchiveSubmittedEvent(
        StopWordArchiveRequest(
          stopWordId: widget.word.stopWordId,
          reason: _reason.text,
        ),
      ),
    );
  }

  void _onResult(BuildContext context, StopWordMutationState state) {
    final failure = state.failure;
    if (failure == null) {
      if (state.status is SuccessStateStatus) {
        Navigator.of(context, rootNavigator: true).pop(true);
      }
      return;
    }
    if (failure.isStopWordStale) {
      Navigator.of(context, rootNavigator: true).pop(false);
      return;
    }
    setState(() => _failureMessage = failure.stopWordMessage(context.l10n));
  }

  bool get _isDirty => _reason.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<StopWordArchiveBloc, StopWordMutationState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onResult,
      builder: (context, state) {
        final busy = state.status.isLoading;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<bool>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: l10n.stopWordRemoveTitle,
            description: l10n.stopWordRemoveDescription(widget.word.term),
            primaryAction: KezinOverlayAction<bool>(
              label: l10n.stopWordRemoveSubmit,
              destructive: true,
              closes: false,
              enabled: !busy,
              loading: busy,
              onPressed: _submit,
            ),
            secondaryAction: KezinOverlayAction<bool>(
              label: l10n.caseActionCancel,
              enabled: !busy,
              closes: false,
              onPressed: () => AdminUnsavedGuard.leave(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KezinSpacing.spacing16,
              children: [
                KezinTextArea(
                  label: l10n.stopWordReasonLabel,
                  controller: _reason,
                  required: true,
                  helperText: l10n.stopWordReasonHelper,
                  errorText: _reasonInvalid ? l10n.stopWordReasonError : null,
                  maxLength: StopWordRules.reasonMaxLength,
                  availability: busy
                      ? KezinFieldAvailability.disabled
                      : KezinFieldAvailability.enabled,
                ),
                if (_failureMessage != null)
                  KezinBanner(
                    tone: KezinBannerTone.error,
                    title: l10n.stopWordErrorTitle,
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
