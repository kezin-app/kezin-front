import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:brand/brand_config.dart';
import 'package:client_feed/src/common/presentation/extensions/client_feed_context_x.dart';
import 'package:client_feed/src/features/onboarding/presentation/blocs/onboarding/onboarding_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The optional guest onboarding at the first launch (BRQ-01 S1 steps 1–2,
/// R2, AC12): a city (default Almaty) and interests, with "Skip". The choices
/// stay on the device; no location permission is asked here. Closing it, by
/// "Continue" or "Skip", leads to the Feed.
@RoutePage()
class OnboardingScreen extends StatelessWidget implements AutoRouteWrapper {
  const OnboardingScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return BlocProvider(
      create: (context) => context.di<OnboardingBloc>()
        ..add(
          OnboardingEvent.started(
            languageCode: languageCode,
          ),
        ),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<OnboardingBloc, OnboardingState>(
      listenWhen: (previous, current) =>
          previous.finishStatus != current.finishStatus,
      listener: (context, state) {
        final status = state.finishStatus;
        // Even a choice that could not be stored closes the screen: the
        // onboarding is optional and must never trap the user.
        if (status is SuccessStateStatus || status is ErrorStateStatus) {
          unawaited(context.router.maybePop());
        }
      },
      builder: (context, state) {
        final bloc = context.read<OnboardingBloc>();
        final data = state.data;
        final saving = state.finishStatus.isLoading;
        return Scaffold(
          body: SafeArea(
            child: switch (data) {
              null => _LoadState(
                failure: switch (state.status) {
                  ErrorStateStatus(:final failure) => failure,
                  _ => null,
                },
                retrying: state.isRetrying,
              ),
              final data => ListView(
                padding: const EdgeInsets.all(KezinSpacing.spacing24),
                children: [
                  Text(
                    l10n.onboardingTitle(BrandConfig.appName),
                    style: context.kezinText.headlineSmall?.copyWith(
                      color: context.kezinColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: KezinSpacing.spacing12),
                  Text(
                    l10n.onboardingDescription,
                    style: context.kezinText.bodyLarge?.copyWith(
                      color: context.kezinColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: KezinSpacing.spacing24),
                  KezinSelectField<String>(
                    label: l10n.onboardingCityLabel,
                    useRootNavigator: true,
                    value: state.cityId,
                    options: [
                      for (final city in data.cities)
                        KezinSelectOption(value: city.id, label: city.name),
                    ],
                    onChanged: (cityId) {
                      if (cityId != null) {
                        bloc.add(OnboardingEvent.cityChanged(cityId));
                      }
                    },
                  ),
                  if (data.categories.isNotEmpty) ...[
                    const SizedBox(height: KezinSpacing.spacing24),
                    Text(
                      l10n.onboardingInterestsTitle,
                      style: context.kezinText.titleMedium?.copyWith(
                        color: context.kezinColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: KezinSpacing.spacing8),
                    Wrap(
                      spacing: KezinSpacing.spacing8,
                      runSpacing: KezinSpacing.spacing8,
                      children: [
                        for (final category in data.categories)
                          KezinFilterChip(
                            label: category.name,
                            selected: state.interestIds.contains(category.id),
                            onSelected: (selected) => bloc.add(
                              OnboardingEvent.interestToggled(
                                id: category.id,
                                selected: selected,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: KezinSpacing.spacing32),
                  KezinButton(
                    label: l10n.onboardingContinue,
                    loading: saving,
                    onPressed: saving
                        ? null
                        : () => bloc.add(const OnboardingEvent.continued()),
                  ),
                  const SizedBox(height: KezinSpacing.spacing8),
                  KezinButton(
                    type: KezinButtonType.text,
                    label: l10n.onboardingSkip,
                    onPressed: saving
                        ? null
                        : () => bloc.add(const OnboardingEvent.skipped()),
                  ),
                ],
              ),
            },
          ),
        );
      },
    );
  }
}

/// Loading, or the failure of loading with Retry and "Skip": the onboarding
/// is optional, so a catalog that cannot be read never blocks the app.
class _LoadState extends StatelessWidget {
  const _LoadState({this.failure, this.retrying = false});

  final Failure? failure;

  /// Retry runs: the error stays and its button shows the loading state.
  final bool retrying;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = this.failure;
    if (failure == null) {
      return KezinAnswerPage(
        status: KezinAnswerPageStatus.loading,
        title: l10n.onboardingLoadingTitle,
        description: l10n.onboardingLoadingDescription,
      );
    }
    final offline = failure is NoConnectionFailure;
    return KezinAnswerPage(
      status: offline
          ? KezinAnswerPageStatus.offline
          : KezinAnswerPageStatus.error,
      illustration: offline
          ? StatusIllustration.offline
          : StatusIllustration.error,
      title: offline ? l10n.onboardingOfflineTitle : l10n.onboardingErrorTitle,
      description: failure.messageTextOrDefault(context),
      primaryActionLabel: l10n.onboardingRetry,
      primaryActionLoading: retrying,
      onPrimaryAction: () => context.read<OnboardingBloc>().add(
        OnboardingEvent.started(
          languageCode: Localizations.localeOf(context).languageCode,
        ),
      ),
      secondaryActionLabel: l10n.onboardingSkip,
      onSecondaryAction: () =>
          context.read<OnboardingBloc>().add(const OnboardingEvent.skipped()),
    );
  }
}
