import 'package:admin_compliance/src/common/presentation/blocs/submit/submit_bloc.dart';
import 'package:admin_compliance/src/common/presentation/extensions/admin_compliance_context_x.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version_actions/legal_text_save_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/extensions/legal_labels_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The text of a draft in one language: title, short summary and full text
/// (Markdown) (BRQ-14 S2 step 2). The button shows the save as its loading
/// state; a failure of the server is written under the fields. Needs the
/// [LegalTextSaveBloc] of the screen.
class LegalTextEditor extends StatefulWidget {
  const LegalTextEditor({
    required this.versionId,
    required this.language,
    required this.text,
    super.key,
  });

  final String versionId;
  final LegalLanguage language;

  /// What the server has for this language, or null when there is no text.
  final LegalDocumentText? text;

  @override
  State<LegalTextEditor> createState() => _LegalTextEditorState();
}

class _LegalTextEditorState extends State<LegalTextEditor> {
  late final _title = TextEditingController(text: widget.text?.title);
  late final _summary = TextEditingController(text: widget.text?.summary);
  late final _body = TextEditingController(text: widget.text?.body);
  bool _invalid = false;

  @override
  void dispose() {
    _title.dispose();
    _summary.dispose();
    _body.dispose();
    super.dispose();
  }

  bool _tooLong(TextEditingController controller, int max) =>
      controller.text.trim().length > max;

  bool _missing(TextEditingController controller) =>
      controller.text.trim().isEmpty;

  void _save() {
    final invalid =
        _missing(_title) ||
        _missing(_summary) ||
        _missing(_body) ||
        _tooLong(_title, LegalDocumentRules.titleMaxLength) ||
        _tooLong(_summary, LegalDocumentRules.summaryMaxLength) ||
        _tooLong(_body, LegalDocumentRules.bodyMaxLength);
    setState(() => _invalid = invalid);
    if (invalid) return;
    context.read<LegalTextSaveBloc>().add(
      SubmitRequestedEvent(
        LegalTextEdit(
          versionId: widget.versionId,
          language: widget.language,
          title: _title.text,
          summary: _summary.text,
          body: _body.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<LegalTextSaveBloc, SubmitState<LegalDocument>>(
      builder: (context, state) {
        final busy = state.status.isLoading;
        final availability = busy
            ? KezinFieldAvailability.disabled
            : KezinFieldAvailability.enabled;
        final failure = state.failure;
        String? requiredError(TextEditingController controller) =>
            _invalid && _missing(controller) ? l10n.legalTextRequired : null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: KezinSpacing.spacing16,
          children: [
            KezinTextField(
              label: l10n.legalTextTitle,
              controller: _title,
              maxLength: LegalDocumentRules.titleMaxLength,
              errorText: requiredError(_title),
              availability: availability,
            ),
            KezinTextArea(
              label: l10n.legalTextSummary,
              controller: _summary,
              helperText: l10n.legalTextSummaryHelper,
              maxLength: LegalDocumentRules.summaryMaxLength,
              errorText: requiredError(_summary),
              availability: availability,
            ),
            KezinTextArea(
              label: l10n.legalTextBody,
              controller: _body,
              helperText: l10n.legalTextBodyHelper,
              maxLength: LegalDocumentRules.bodyMaxLength,
              errorText: requiredError(_body),
              availability: availability,
            ),
            if (failure != null)
              KezinBanner(
                tone: KezinBannerTone.error,
                title: l10n.legalErrorTitle,
                message: failure.legalMessage(l10n),
              ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: KezinButton(
                label: l10n.legalTextSave(widget.language.code),
                type: KezinButtonType.outlined,
                expand: false,
                loading: busy,
                onPressed: _save,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The text of a version in one language, read-only.
class LegalTextReader extends StatelessWidget {
  const LegalTextReader({required this.text, super.key});

  /// The text, or null when this language has none.
  final LegalDocumentText? text;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final styles = context.kezinText;
    final scheme = context.kezinColors;
    final text = this.text;
    if (text == null) {
      return Text(
        l10n.legalTextMissing,
        style: styles.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: KezinSpacing.spacing12,
      children: [
        SelectableText(text.title, style: styles.titleMedium),
        SelectableText(text.summary, style: styles.bodyMedium),
        SelectableText(text.body, style: styles.bodyMedium),
      ],
    );
  }
}
