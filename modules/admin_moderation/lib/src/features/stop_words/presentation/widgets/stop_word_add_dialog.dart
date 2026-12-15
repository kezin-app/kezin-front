import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_create/stop_word_create_bloc.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/blocs/stop_word_mutation_state.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/extensions/stop_word_labels_x.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/widgets/stop_word_form_fields.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/ui_desktop.dart';

/// The dialog in which a moderator adds a stop word with its language and
/// severity (BRQ-04 S5 steps 2-3, R11). It explains what a clear and an
/// ambiguous match do. It stays open on a failure, writing the server's
/// error in it (a duplicate says so); it closes when the term is saved
/// (completes with true). Needs the [StopWordCreateBloc] of the screen.
abstract final class StopWordAddDialog {
  static Future<bool> show(BuildContext context) async {
    final bloc = context.read<StopWordCreateBloc>()
      ..add(const StopWordCreateResetEvent());
    final done = await KezinDialog.show<bool>(
      context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: const StopWordAddDialogContent(),
      ),
    );
    return done ?? false;
  }
}

class StopWordAddDialogContent extends StatefulWidget {
  const StopWordAddDialogContent({super.key});

  @override
  State<StopWordAddDialogContent> createState() =>
      _StopWordAddDialogContentState();
}

class _StopWordAddDialogContentState extends State<StopWordAddDialogContent> {
  final _term = TextEditingController();
  StopWordLanguage _language = StopWordLanguage.ru;
  StopWordSeverity _severity = StopWordSeverity.clear;
  bool _termInvalid = false;
  String? _failureMessage;

  @override
  void dispose() {
    _term.dispose();
    super.dispose();
  }

  void _submit() {
    final length = _term.text.trim().length;
    final invalid =
        length < StopWordRules.termMinLength ||
        length > StopWordRules.termMaxLength;
    setState(() {
      _termInvalid = invalid;
      _failureMessage = null;
    });
    if (invalid) return;
    context.read<StopWordCreateBloc>().add(
      StopWordCreateSubmittedEvent(
        StopWordCreateRequest(
          term: _term.text,
          language: _language,
          severity: _severity,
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
    setState(() => _failureMessage = failure.stopWordMessage(context.l10n));
  }

  bool get _isDirty =>
      _language != StopWordLanguage.ru ||
      _severity != StopWordSeverity.clear ||
      _term.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<StopWordCreateBloc, StopWordMutationState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onResult,
      builder: (context, state) {
        final busy = state.status.isLoading;
        return AdminUnsavedGuard(
          isDirty: () => _isDirty,
          child: KezinDialog<bool>(
            onClose: () => AdminUnsavedGuard.leave(context),
            title: l10n.stopWordAddTitle,
            description: l10n.stopWordAddDescription,
            primaryAction: KezinOverlayAction<bool>(
              label: l10n.stopWordAddSubmit,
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
                StopWordFormFields(
                  term: _term,
                  language: _language,
                  severity: _severity,
                  busy: busy,
                  termError: _termInvalid ? l10n.stopWordTermError : null,
                  onLanguageChanged: (value) =>
                      setState(() => _language = value),
                  onSeverityChanged: (value) =>
                      setState(() => _severity = value),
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
