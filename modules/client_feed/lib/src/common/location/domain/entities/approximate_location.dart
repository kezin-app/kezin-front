import 'package:equatable/equatable.dart';

/// The approximate position of the device, kept in memory only (BRQ-03 R8,
/// BRQ-14 R8): both values are rounded to 2 decimals (about 1 km), the
/// precision the feed accepts.
class ApproximateLocation extends Equatable {
  /// Rounds [latitude] and [longitude] to 2 decimals.
  factory ApproximateLocation.rounded({
    required double latitude,
    required double longitude,
  }) => ApproximateLocation._(_round(latitude), _round(longitude));

  const ApproximateLocation._(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  static double _round(double value) => (value * 100).roundToDouble() / 100;

  @override
  List<Object?> get props => [latitude, longitude];
}
