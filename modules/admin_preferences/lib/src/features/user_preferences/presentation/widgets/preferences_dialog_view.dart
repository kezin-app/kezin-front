import 'package:admin_preferences/src/common/config/constants/admin_preferences_constants.dart';
import 'package:admin_preferences/src/common/presentation/extensions/admin_preferences_context_x.dart';
import 'package:admin_preferences/src/features/user_preferences/presentation/blocs/locale/locale_bloc.dart';
import 'package:admin_preferences/src/features/user_preferences/presentation/blocs/theme/theme_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

class PreferencesDialogView extends StatefulWidget {
  const PreferencesDialogView({super.key});

  @override
  State<PreferencesDialogView> createState() => _PreferencesDialogViewState();
}

class _PreferencesDialogViewState extends State<PreferencesDialogView>
    with SingleTickerProviderStateMixin, UiFailureHandlerMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedThemeMode = context.select<ThemeBloc, UserTheme?>(
      (bloc) => bloc.state.themeMode,
    );
    final selectedLanguageCode = context.select<LocaleBloc, String?>(
      (bloc) => bloc.state.languageCode,
    );

    return MultiBlocListener(
      listeners: [
        BlocListener<ThemeBloc, ThemeState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) async {
            if (state.status case ErrorStateStatus(:final failure)) {
              await handleFailure(failure, context);
            }
          },
        ),
        BlocListener<LocaleBloc, LocaleState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) async {
            if (state.status case ErrorStateStatus(:final failure)) {
              await handleFailure(failure, context);
            }
          },
        ),
      ],
      child: Column(
        children: [
          TabBar(
            controller: _tabController,
            tabs: [
              Tab(text: context.l10n.appearanceTitle),
              Tab(text: context.l10n.languageTitle),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                BlocBuilder<ThemeBloc, ThemeState>(
                  builder: (context, state) => ListView(
                    children: [
                      KezinListView(
                        groups: [
                          KezinListGroup(
                            children: [
                              for (final (theme, title) in [
                                (UserTheme.system, context.l10n.themeSystem),
                                (UserTheme.light, context.l10n.themeLight),
                                (UserTheme.dark, context.l10n.themeDark),
                              ])
                                KezinSettingsRow(
                                  title: title,
                                  accessory: KezinSettingsAccessory.check,
                                  selected: selectedThemeMode == theme,
                                  loading:
                                      state.status.isLoading &&
                                      state.themeMode == theme,
                                  onTap:
                                      selectedThemeMode == theme ||
                                          state.status.isLoading
                                      ? null
                                      : () => context
                                            .read<ThemeBloc>()
                                            .setThemeMode(theme),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                BlocBuilder<LocaleBloc, LocaleState>(
                  builder: (context, state) => ListView(
                    children: [
                      KezinListView(
                        groups: [
                          KezinListGroup(
                            children: [
                              _LanguageTile(
                                state: state,
                                selectedLanguageCode: selectedLanguageCode,
                                title: context.l10n.languageKazakhNative,
                                subtitle: context.l10n.languageKazakh,
                                languageCode: AdminPreferencesConstants
                                    .kazakh
                                    .languageCode,
                              ),
                              _LanguageTile(
                                state: state,
                                selectedLanguageCode: selectedLanguageCode,
                                title: context.l10n.languageRussianNative,
                                subtitle: context.l10n.languageRussian,
                                languageCode: AdminPreferencesConstants
                                    .russian
                                    .languageCode,
                              ),
                              _LanguageTile(
                                state: state,
                                selectedLanguageCode: selectedLanguageCode,
                                title: context.l10n.languageEnglishNative,
                                subtitle: context.l10n.languageEnglish,
                                languageCode: AdminPreferencesConstants
                                    .english
                                    .languageCode,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One language: a check row that selects [languageCode]. The selected
/// row and every row while a change runs take no taps, so a request is
/// never repeated or raced.
class _LanguageTile extends StatelessWidget implements KezinGroupedRow {
  const _LanguageTile({
    required this.state,
    required this.selectedLanguageCode,
    required this.title,
    required this.subtitle,
    required this.languageCode,
  });

  final LocaleState state;
  final String? selectedLanguageCode;
  final String title;
  final String subtitle;
  final String languageCode;

  @override
  bool get hasLeading => false;

  @override
  Widget build(BuildContext context) => KezinSettingsRow(
    title: title,
    description: subtitle,
    accessory: KezinSettingsAccessory.check,
    selected: selectedLanguageCode == languageCode,
    loading: state.status.isLoading && state.languageCode == languageCode,
    onTap: selectedLanguageCode == languageCode || state.status.isLoading
        ? null
        : () => context.read<LocaleBloc>().setLocale(languageCode),
  );
}
