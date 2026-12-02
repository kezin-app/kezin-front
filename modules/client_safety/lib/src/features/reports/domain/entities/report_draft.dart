import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:shared/shared.dart';

/// A report as the user filled it in (BRQ-11 S1 step 2). [idempotencyKey] is
/// one per user action: a retry or a queued send repeats it, so the server
/// answers with the same case.
class ReportDraft extends Equatable {
  const ReportDraft({
    required this.kind,
    required this.targetId,
    required this.categoryCode,
    required this.description,
    required this.idempotencyKey,
    this.evidence = const [],
    this.happenedOffline = false,
    this.offlineDate,
    this.contactAllowed = false,
    this.isDepictedPerson = false,
  });

  final ReportTargetKind kind;
  final String? targetId;
  final String categoryCode;
  final String description;
  final String idempotencyKey;

  /// Screenshots, at most three; uploaded when the report is sent.
  final List<AppPickedFile> evidence;
  final bool happenedOffline;
  final DateTime? offlineDate;
  final bool contactAllowed;

  /// Category R13 on an image: the reporter is the identifiable person.
  final bool isDepictedPerson;

  @override
  List<Object?> get props => [
    kind,
    targetId,
    categoryCode,
    description,
    idempotencyKey,
    evidence,
    happenedOffline,
    offlineDate,
    contactAllowed,
    isDepictedPerson,
  ];
}
