import 'package:equatable/equatable.dart';

/// What the person asked for (`AdminDataSubjectRequestKind`, BRQ-13 S3
/// step 3).
enum DataRequestKind { export, deletion }

/// Where a request stands (BRQ-13 A12): waiting for the code the person
/// reads back, verified, executed, or rejected for good.
enum DataRequestStatus { awaitingVerification, verified, executed, rejected }

/// How the request reached the company, outside the app.
enum DataRequestChannel { email, letter, phoneCall, other }

/// A data-subject request registered by staff (`AdminDataSubjectRequest
/// Response`). [dueOn] is the server's date: 10 working days for an export,
/// 15 for a deletion, from the execution; the client never computes it
/// (BRQ-13 R8).
final class DataRequest extends Equatable {
  const DataRequest({
    required this.requestId,
    required this.userId,
    required this.kind,
    required this.status,
    required this.channel,
    required this.receivedAt,
    required this.createdBy,
    required this.createdAt,
    this.note,
    this.verificationExpiresAt,
    this.verifiedAt,
    this.executedAt,
    this.dueOn,
    this.exportId,
    this.deletionId,
  });

  final String requestId;
  final String userId;
  final DataRequestKind kind;
  final DataRequestStatus status;
  final DataRequestChannel channel;
  final DateTime receivedAt;
  final String? note;

  /// When the code stops working (30 minutes after it was sent).
  final DateTime? verificationExpiresAt;
  final DateTime? verifiedAt;
  final DateTime? executedAt;

  /// The day the job is due, as the server sent it (`2026-12-15`).
  final String? dueOn;
  final String? exportId;
  final String? deletionId;
  final String createdBy;
  final DateTime createdAt;

  bool get isExecuted => status == DataRequestStatus.executed;

  /// Whether the next step is entering the code.
  bool get awaitsCode => status == DataRequestStatus.awaitingVerification;

  /// Whether staff may run the request.
  bool get canExecute => status == DataRequestStatus.verified;

  @override
  List<Object?> get props => [
    requestId,
    userId,
    kind,
    status,
    channel,
    receivedAt,
    note,
    verificationExpiresAt,
    verifiedAt,
    executedAt,
    dueOn,
    exportId,
    deletionId,
    createdBy,
    createdAt,
  ];
}

/// One page of a user's requests.
final class DataRequestPage extends Equatable {
  const DataRequestPage({
    required this.requests,
    required this.page,
    required this.totalPages,
    required this.totalItems,
  });

  final List<DataRequest> requests;
  final int page;
  final int totalPages;
  final int totalItems;

  @override
  List<Object?> get props => [requests, page, totalPages, totalItems];
}

/// What the screen may do for the signed-in role: Admin and Super admin
/// register, verify and execute; Support only reads (BRQ-13 4.2).
final class OpenedDataRequests extends Equatable {
  const OpenedDataRequests({required this.page, required this.canManage});

  final DataRequestPage page;
  final bool canManage;

  @override
  List<Object?> get props => [page, canManage];
}
