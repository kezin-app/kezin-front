import 'package:equatable/equatable.dart';

/// One selectable category of a report (BRQ-11 R1, `reports_list_categories`).
class ReportCategory extends Equatable {
  const ReportCategory({
    required this.code,
    required this.label,
    required this.showsEmergencyHint,
    required this.allowsImageRightsClaim,
  });

  /// `r1` ... `r17`.
  final String code;
  final String label;

  /// R1: "If you are in danger now, call 112" (A5, AC2).
  final bool showsEmergencyHint;

  /// R13: "My image is published without consent" (S5).
  final bool allowsImageRightsClaim;

  @override
  List<Object?> get props => [
    code,
    label,
    showsEmergencyHint,
    allowsImageRightsClaim,
  ];
}
