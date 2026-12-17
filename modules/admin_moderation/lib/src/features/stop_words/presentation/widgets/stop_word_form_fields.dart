import 'package:admin_moderation/src/common/presentation/extensions/admin_moderation_context_x.dart';
import 'package:admin_moderation/src/features/stop_words/domain/entities/stop_word.dart';
import 'package:admin_moderation/src/features/stop_words/presentation/extensions/stop_word_labels_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The term, language and severity of a stop word, shared by the dialogs
/// that add and edit one (BRQ-04 S5 steps 2-3). With a null
/// [onLanguageChanged] the language is fixed: a term keeps its language.
class StopWordFormFields extends StatelessWidget {
  const StopWordFormFields({
    required this.term,
    required this.language,
    required this.severity,
    required this.onSeverityChanged,
    required this.busy,
    this.onLanguageChanged,
    this.termError,
    super.key,
  });

  final TextEditingController term;
  final StopWordLanguage language;
  final StopWordSeverity severity;
  final ValueChanged<StopWordSeverity> onSeverityChanged;
  final ValueChanged<StopWordLanguage>? onLanguageChanged;
  final bool busy;
  final String? termError;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onLanguageChanged = this.onLanguageChanged;
    final availability = busy
        ? DsFieldAvailability.disabled
        : DsFieldAvailability.enabled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing16,
      children: [
        DsTextField(
          label: l10n.stopWordTermLabel,
          controller: term,
          required: true,
          helperText: l10n.stopWordTermHelper,
          errorText: termError,
          maxLength: StopWordRules.termMaxLength,
          availability: availability,
        ),
        DsSelectField<StopWordLanguage>(
          label: l10n.stopWordLanguageLabel,
          options: [
            for (final value in StopWordLanguage.values)
              DsSelectOption(value: value, label: value.label(l10n)),
          ],
          value: language,
          required: true,
          onChanged: busy || onLanguageChanged == null
              ? null
              : (value) {
                  if (value != null) onLanguageChanged(value);
                },
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: DsSpacing.spacing8,
          children: [
            // The radio group carries this name for screen readers.
            ExcludeSemantics(
              child: Text(
                l10n.stopWordSeverityLabel,
                style: context.dsText.titleMedium?.copyWith(
                  color: context.dsColors.onSurface,
                ),
              ),
            ),
            DsRadioGroup<StopWordSeverity>(
              groupValue: severity,
              semanticLabel: l10n.stopWordSeverityLabel,
              onChanged: (value) {
                if (!busy) onSeverityChanged(value);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: DsSpacing.spacing8,
                children: [
                  for (final value in StopWordSeverity.values)
                    DsRadio<StopWordSeverity>(
                      value: value,
                      label: value.label(l10n),
                      description: value.hint(l10n),
                      availability: availability,
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
