import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/profile_editor_data.dart';
import 'package:client_profile/src/features/profile_editor/domain/rules/display_name_rule.dart';
import 'package:client_profile/src/features/profile_editor/presentation/blocs/profile_editor/profile_editor_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The fields of the profile editor and its Save button.
class ProfileEditorForm extends StatefulWidget {
  const ProfileEditorForm({
    required this.data,
    required this.draft,
    required this.saving,
    required this.dirty,
    required this.onSave,
    this.nameError,
    super.key,
  });

  final ProfileEditorData data;
  final EditableProfile draft;
  final bool saving;
  final bool dirty;
  final String? nameError;
  final VoidCallback onSave;

  /// The language chips, in the order of the own profile.
  static const languageCodes = ['ru', 'kk', 'en', 'other'];

  @override
  State<ProfileEditorForm> createState() => _ProfileEditorFormState();
}

class _ProfileEditorFormState extends State<ProfileEditorForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.draft.displayName,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.kezinText;
    final scheme = context.kezinColors;
    final bloc = context.read<ProfileEditorBloc>();
    final draft = widget.draft;
    final languageLabels = {
      'ru': l10n.ownProfileLanguageRu,
      'kk': l10n.ownProfileLanguageKk,
      'en': l10n.ownProfileLanguageEn,
      'other': l10n.ownProfileLanguageOther,
    };
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // Tapping outside a field hides the keyboard; not an action to
      // announce.
      excludeFromSemantics: true,
      onTap: () => FocusScope.of(context).unfocus(),
      child: ListView(
        padding: const EdgeInsets.all(KezinSpacing.spacing16),
        children: [
          KezinTextField(
            label: l10n.profileEditorNameLabel,
            controller: _name,
            required: true,
            helperText: l10n.profileEditorNameHelper(
              DisplayNameRule.minLength,
              DisplayNameRule.maxLength,
            ),
            errorText: widget.nameError,
            maxLength: DisplayNameRule.maxLength,
            showCounter: true,
            textCapitalization: TextCapitalization.words,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            onChanged: (name) => bloc.add(ProfileEditorEvent.nameChanged(name)),
          ),
          const SizedBox(height: KezinSpacing.spacing24),
          KezinSelectField<String>(
            label: l10n.profileEditorCityLabel,
            required: true,
            useRootNavigator: true,
            value: draft.cityId,
            options: [
              for (final city in widget.data.cities)
                KezinSelectOption(value: city.id, label: city.name),
            ],
            onChanged: widget.saving
                ? null
                : (cityId) {
                    if (cityId != null) {
                      bloc.add(ProfileEditorEvent.cityChanged(cityId));
                    }
                  },
          ),
          if (widget.data.categories.isNotEmpty) ...[
            const SizedBox(height: KezinSpacing.spacing24),
            Text(
              l10n.profileEditorInterestsTitle,
              style: text.titleMedium?.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: KezinSpacing.spacing8),
            Wrap(
              spacing: KezinSpacing.spacing8,
              runSpacing: KezinSpacing.spacing8,
              children: [
                for (final category in widget.data.categories)
                  KezinFilterChip(
                    label: category.name,
                    selected: draft.interestIds.contains(category.id),
                    onSelected: (selected) => bloc.add(
                      ProfileEditorEvent.interestToggled(
                        id: category.id,
                        selected: selected,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: KezinSpacing.spacing24),
          Text(
            l10n.profileEditorLanguagesTitle,
            style: text.titleMedium?.copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: KezinSpacing.spacing8),
          Wrap(
            spacing: KezinSpacing.spacing8,
            runSpacing: KezinSpacing.spacing8,
            children: [
              for (final code in ProfileEditorForm.languageCodes)
                KezinFilterChip(
                  label: languageLabels[code] ?? code,
                  selected: draft.languages.contains(code),
                  onSelected: (selected) => bloc.add(
                    ProfileEditorEvent.languageToggled(
                      code: code,
                      selected: selected,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: KezinSpacing.spacing32),
          KezinButton(
            label: l10n.profileEditorSave,
            loading: widget.saving,
            onPressed: widget.dirty && !widget.saving ? widget.onSave : null,
          ),
        ],
      ),
    );
  }
}
