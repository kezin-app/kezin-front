import 'package:equatable/equatable.dart';

/// What the participants pay outside the app (BRQ-04 A4). The app handles no
/// payments.
class EventCostOutside extends Equatable {
  const EventCostOutside({
    required this.amountKzt,
    required this.covers,
    this.howPaid,
  });

  final int amountKzt;
  final String covers;
  final String? howPaid;

  @override
  List<Object?> get props => [amountKzt, covers, howPaid];
}
