import 'package:equatable/equatable.dart';

/// A complaint of a guest (BRQ-11 A1): about a Published Public Event
/// ([eventId] set) or about the app itself ([eventId] null). The reply with the
/// case number comes to [email].
class GuestComplaintDraft extends Equatable {
  const GuestComplaintDraft({
    required this.email,
    required this.categoryCode,
    required this.description,
    this.eventId,
    this.happenedOffline = false,
    this.offlineDate,
  });

  final String email;
  final String? eventId;
  final String categoryCode;
  final String description;
  final bool happenedOffline;
  final DateTime? offlineDate;

  @override
  List<Object?> get props => [
    email,
    eventId,
    categoryCode,
    description,
    happenedOffline,
    offlineDate,
  ];
}
