import 'package:client_feed/src/common/location/domain/entities/approximate_location.dart';
import 'package:equatable/equatable.dart';

/// What "near you" is based on right now; the feed sends it as `near_lat` /
/// `near_lng` or `district_id` (BRQ-03 S2, S6).
sealed class NearYouSelection extends Equatable {
  const NearYouSelection();

  @override
  List<Object?> get props => const [];
}

/// Neither a position nor a district: the manual city only.
class NearYouNothing extends NearYouSelection {
  const NearYouNothing();
}

/// The approximate position of the device.
class NearYouPoint extends NearYouSelection {
  const NearYouPoint(this.location);

  final ApproximateLocation location;

  @override
  List<Object?> get props => [location];
}

/// The district the person chose.
class NearYouInDistrict extends NearYouSelection {
  const NearYouInDistrict(this.districtId);

  final String districtId;

  @override
  List<Object?> get props => [districtId];
}
