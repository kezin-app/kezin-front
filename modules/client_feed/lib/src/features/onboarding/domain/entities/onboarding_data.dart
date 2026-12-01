import 'package:equatable/equatable.dart';
import 'package:shared/shared.dart';

/// What the guest onboarding shows (BRQ-01 S1 step 1): the cities and the
/// interests to choose from, the default city, and any earlier choices.
class OnboardingData extends Equatable {
  const OnboardingData({
    required this.cities,
    required this.categories,
    required this.defaultCityId,
    required this.saved,
  });

  final List<CatalogCity> cities;
  final List<CatalogCategory> categories;

  /// Almaty, or the catalog's default city.
  final String defaultCityId;

  /// The choices made before (shown again if the onboarding reopens).
  final GuestChoices saved;

  @override
  List<Object?> get props => [cities, categories, defaultCityId, saved];
}
