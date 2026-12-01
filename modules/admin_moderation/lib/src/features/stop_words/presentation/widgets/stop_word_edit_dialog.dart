import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_mutation_state.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_update/stop_word_update_bloc.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/extensions/stop_word_labels_x.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/widgets/stop_word_form_fields.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The dialog in which a moderator edits the term or the severity of a stop
/// word, for example after a legitimate text matched (BRQ-04 A15, R11), with
/// an optional reason for the audit trail. The language is fixed. It stays
/// open on a failure; it closes when the change is saved (completes with
/// true) or when the term was removed meanwhile (completes with false, so
/// the list reloads). Needs the [StopWordUpdateBloc] of the screen.
abstract final class StopWordEditDialog {
  static Future<bool> show(
    BuildContext context, {
    required StopWord word,
  }) async {
    final bloc = context.read<StopWordUpdateBloc>()
      ..add(const StopWordUpdateResetEvent());
    final done = await KezinDialog.show<bool>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: StopWordEditDialogContent(word: word),
      ),
    );
    return done ?? false;
  }
}

class StopWordEditDialogContent extends StatefulWidget {
  const StopWordEditDialogContent({required this.word, super.key});

  final StopWord word;

  @override
  State<StopWordEditDialogContent> createState() =>
      _StopWordEditDialogContentState();
}

class _StopWordEditDialogContentState extends State<StopWordEditDialogContent> {
  late final _term = TextEditingController(text: widget.word.term);
  final _reason = TextEditingController();
  late StopWordSeverity _severity = widget.word.severity;
  bool _termInvalid = false;
  bool _reasonInvalid = false;
  bool _unchanged = false;
  String? _failureMessage;

  @override
  void dispose() {
    _term.dispose();
    _reason.dispose();
    super.dispose();
  }

  void _submit() {
    final term = _term.text.trim();
    final reason = _reason.text.trim();
    final termInvalid =
        term.length < StopWordRules.termMinLength ||
        term.length > StopWordRules.termMaxLength;
    final reasonInvalid =
        reason.isNotEmpty &&
        (reason.length < StopWordRules.reasonMinLength ||
            reason.length > StopWordRules.reasonMaxLength);
    final termChanged = term != widget.word.term;
    final severityChanged = _severity != widget.word.severity;
    final unchanged = !termInvalid && !termChanged && !severityChanged;
    setState(() {
      _termInvalid = termInvalid;
      _reasonInvalid = reasonInvalid;
      _unchanged = unchanged;
      _failureMessage = null;
    });
    if (termInvalid || reasonInvalid || unchanged) return;
    context.read<StopWordUpdateBloc>().add(
      StopWordUpdateSubmittedEvent(
        StopWordUpdateRequest(
          stopWordId: widget.word.stopWordId,
          term: termChanged ? term : null,
          severity: severityChanged ? _severity : null,
          reason: reason,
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
      // The list reloads behind the dialog and shows the term as gone.
      Navigator.of(context, rootNavigator: true).pop(false);
      return;
    }
    setState(() => _failureMessage = failure.stopWordMessage(context.l10n));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<StopWordUpdateBloc, StopWordMutationState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onResult,
      builder: (context, state) {
        final busy = state.status.isLoading;
        return KezinDialog<bool>(
          title: l10n.stopWordEditTitle,
          description: l10n.stopWordEditDescription,
          primaryAction: KezinOverlayAction<bool>(
            label: l10n.stopWordEditSubmit,
            closes: false,
            enabled: !busy,
            loading: busy,
            onPressed: _submit,
          ),
          secondaryAction: KezinOverlayAction<bool>(
            label: l10n.caseActionCancel,
            value: false,
            enabled: !busy,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KezinSpacing.spacing16,
            children: [
              StopWordFormFields(
                term: _term,
                language: widget.word.language,
                severity: _severity,
                busy: busy,
                termError: _termInvalid ? l10n.stopWordTermError : null,
                onSeverityChanged: (value) => setState(() => _severity = value),
              ),
              KezinTextArea(
                label: l10n.stopWordReasonOptionalLabel,
                controller: _reason,
                helperText: l10n.stopWordReasonOptionalHelper,
                errorText: _reasonInvalid
                    ? l10n.stopWordReasonOptionalError
                    : null,
                maxLength: StopWordRules.reasonMaxLength,
                availability: busy
                    ? KezinFieldAvailability.disabled
                    : KezinFieldAvailability.enabled,
              ),
              if (_unchanged)
                KezinBanner(
                  tone: KezinBannerTone.warning,
                  title: l10n.stopWordEditUnchanged,
                ),
              if (_failureMessage != null)
                KezinBanner(
                  tone: KezinBannerTone.error,
                  title: l10n.stopWordErrorTitle,
                  message: _failureMessage,
                ),
            ],
          ),
        );
      },
    );
  }
}
