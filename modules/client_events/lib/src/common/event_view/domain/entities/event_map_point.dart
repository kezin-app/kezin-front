import 'package:equatable/equatable.dart';

/// A place on the map: its address text and WGS84 point (BRQ-14 S3.1).
class EventMapPoint extends Equatable {
  const EventMapPoint({
    required this.address,
    required this.latitude,
    required this.longitude,
    this.note,
  });

  final String address;
  final double latitude;
  final double longitude;

  /// The Meeting Point's free-text note, for example "at the main gate".
  final String? note;

  @override
  List<Object?> get props => [address, latitude, longitude, note];
}
