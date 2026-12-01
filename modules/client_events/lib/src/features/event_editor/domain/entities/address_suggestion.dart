import 'package:equatable/equatable.dart';

/// An address found by the address search, with its map point (BRQ-04 S7.5).
class AddressSuggestion extends Equatable {
  const AddressSuggestion({
    required this.label,
    required this.text,
    required this.latitude,
    required this.longitude,
  });

  final String label;
  final String text;
  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [label, text, latitude, longitude];
}
