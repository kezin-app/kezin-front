import 'package:equatable/equatable.dart';

/// The acknowledgment of a guest complaint (BRQ-11 R2): the case number and
/// the reply deadline. The reply itself comes by e-mail.
class GuestComplaintReceipt extends Equatable {
  const GuestComplaintReceipt({required this.caseNumber, required this.dueAt});

  final String caseNumber;
  final DateTime dueAt;

  @override
  List<Object?> get props => [caseNumber, dueAt];
}
