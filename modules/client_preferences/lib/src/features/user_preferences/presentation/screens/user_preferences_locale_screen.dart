import 'package:auto_route/auto_route.dart';
import 'package:client_preferences/src/common/config/constants/client_preferences_constants.dart';
import 'package:client_preferences/src/common/presentation/extensions/client_preferences_context_x.dart';
import 'package:client_preferences/src/features/user_preferences/presentation/blocs/locale/locale_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

@RoutePage()
class UserPreferencesLocaleScreen extends StatelessWidget
    with UiFailureHandlerMixin {
  const UserPreferencesLocaleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedLanguageCode = context.select<LocaleBloc, String?>(
      (bloc) => bloc.state.languageCode,
    );

    return BlocListener<LocaleBloc, LocaleState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) async {
        if (state.status case ErrorStateStatus(:final failure)) {
          await handleFailure(failure, context);
        }
      },
      child: Scaffold(
        appBar: KezinAppBar(title: context.l10n.languageTitle),
        body: SafeArea(
          child: BlocBuilder<LocaleBloc, LocaleState>(
            // The selected row and every row while a change runs take no
            // taps, so a request is never repeated or raced.
            builder: (context, state) {
              final loadingCode = state.status.isLoading
                  ? state.languageCode
                  : null;
              return ListView(
                children: [
                  KezinListView(
                    groups: [
                      KezinListGroup(
                        children: [
                          KezinSettingsRow(
                            title: context.l10n.languageSystemDefault,
                            accessory: KezinSettingsAccessory.check,
                            selected: selectedLanguageCode == null,
                            loading:
                                state.status.isLoading &&
                                selectedLanguageCode == null,
                            onTap:
                                selectedLanguageCode == null ||
                                    state.status.isLoading
                                ? null
                                : () => context.read<LocaleBloc>().add(
                                    const LocaleEvent.systemSelected(),
                                  ),
                          ),
                          for (final (code, title, description) in [
                            (
                              ClientPreferencesConstants.kazakh.languageCode,
                              context.l10n.languageKazakhNative,
                              context.l10n.languageKazakh,
                            ),
                            (
                              ClientPreferencesConstants.russian.languageCode,
                              context.l10n.languageRussianNative,
                              context.l10n.languageRussian,
                            ),
                            (
                              ClientPreferencesConstants.english.languageCode,
                              context.l10n.languageEnglishNative,
                              context.l10n.languageEnglish,
                            ),
                          ])
                            KezinSettingsRow(
                              title: title,
                              description: description,
                              accessory: KezinSettingsAccessory.check,
                              selected: selectedLanguageCode == code,
                              loading: loadingCode == code,
                              onTap:
                                  selectedLanguageCode == code ||
                                      state.status.isLoading
                                  ? null
                                  : () => context.read<LocaleBloc>().setLocale(
                                      code,
                                    ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
