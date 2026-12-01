import 'package:client_feed/src/common/location/domain/entities/approximate_location.dart';
import 'package:equatable/equatable.dart';

/// The result of one attempt to use "near you" (BRQ-03 S6).
sealed class NearYouOutcome extends Equatable {
  const NearYouOutcome();

  @override
  List<Object?> get props => const [];
}

/// The position is known.
class NearYouLocated extends NearYouOutcome {
  const NearYouLocated(this.location);

  final ApproximateLocation location;

  @override
  List<Object?> get props => [location];
}

/// The first use: the in-app explanation comes before the system dialog.
class NearYouNeedsExplanation extends NearYouOutcome {
  const NearYouNeedsExplanation();
}

/// No position (denied, service off, unreadable): the person picks a
/// district.
class NearYouNeedsDistrict extends NearYouOutcome {
  const NearYouNeedsDistrict();
}

/// Denied permanently: the banner "Open settings" shows and the chosen
/// district stays.
class NearYouNeedsSettings extends NearYouOutcome {
  const NearYouNeedsSettings();
}

/// A silent check found nothing to do (never asked, no prompt allowed).
class NearYouIdle extends NearYouOutcome {
  const NearYouIdle();
}
