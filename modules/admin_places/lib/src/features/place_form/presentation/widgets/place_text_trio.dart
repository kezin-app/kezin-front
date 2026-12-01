import 'package:admin_places/src/common/presentation/extensions/admin_places_context_x.dart';
import 'package:admin_places/src/features/place_form/presentation/controllers/place_form_controller.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// One curated text in Russian, Kazakh and English (Q-PLACES-1): three fields
/// under one heading. Russian is the base; Kazakh and English are optional.
class PlaceTextTrio extends StatelessWidget {
  const PlaceTextTrio({
    required this.label,
    required this.controllers,
    required this.maxLength,
    required this.availability,
    super.key,
    this.area = false,
    this.required = false,
    this.errorText,
    this.helperText,
  });

  final String label;
  final PlaceTextControllers controllers;
  final int maxLength;
  final KezinFieldAvailability availability;

  /// A multi-line field instead of a single line.
  final bool area;

  /// Whether all three languages are required (names), instead of only the
  /// Russian base of a text that is filled in.
  final bool required;
  final String? errorText;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    final helper = helperText;
    final error = errorText;
    final fields = <(String, TextEditingController)>[
      (l10n.placeFormLanguageRu, controllers.ru),
      (l10n.placeFormLanguageKk, controllers.kk),
      (l10n.placeFormLanguageEn, controllers.en),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KezinSpacing.spacing8,
        children: [
          Text(
            label,
            style: text.titleSmall?.copyWith(color: scheme.onSurface),
          ),
          if (helper != null)
            Text(
              helper,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          Wrap(
            spacing: KezinSpacing.spacing12,
            runSpacing: KezinSpacing.spacing12,
            children: [
              for (final (language, controller) in fields)
                SizedBox(
                  width: 360,
                  child: area
                      ? KezinTextArea(
                          label: '$label · $language',
                          controller: controller,
                          maxLength: maxLength,
                          required: required,
                          availability: availability,
                        )
                      : KezinTextField(
                          label: '$label · $language',
                          controller: controller,
                          maxLength: maxLength,
                          required: required,
                          availability: availability,
                        ),
                ),
            ],
          ),
          if (error != null)
            Text(
              error,
              style: text.bodySmall?.copyWith(color: scheme.error),
            ),
        ],
      ),
    );
  }
}
