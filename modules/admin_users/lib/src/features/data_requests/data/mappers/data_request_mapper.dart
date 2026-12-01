import 'package:admin_api/admin_api.dart';
import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';

extension DataRequestKindApiMapper on DataRequestKind {
  AdminDataSubjectRequestKind toApi() => switch (this) {
    DataRequestKind.export => AdminDataSubjectRequestKind.export2,
    DataRequestKind.deletion => AdminDataSubjectRequestKind.deletion,
  };
}

extension DataRequestChannelApiMapper on DataRequestChannel {
  AdminDataSubjectRequestCreateRequestReceivedVia toApi() => switch (this) {
    DataRequestChannel.email =>
      AdminDataSubjectRequestCreateRequestReceivedVia.email,
    DataRequestChannel.letter =>
      AdminDataSubjectRequestCreateRequestReceivedVia.letter,
    DataRequestChannel.phoneCall =>
      AdminDataSubjectRequestCreateRequestReceivedVia.phoneCall,
    DataRequestChannel.other =>
      AdminDataSubjectRequestCreateRequestReceivedVia.other,
  };
}

extension DataRequestResponseMapper on AdminDataSubjectRequestResponse {
  DataRequest toEntity() => DataRequest(
    requestId: requestId,
    userId: userId,
    kind: switch (kind) {
      AdminDataSubjectRequestKind.export2 => DataRequestKind.export,
      AdminDataSubjectRequestKind.deletion => DataRequestKind.deletion,
    },
    status: switch (status) {
      AdminDataSubjectRequestStatus.awaitingVerification =>
        DataRequestStatus.awaitingVerification,
      AdminDataSubjectRequestStatus.verified => DataRequestStatus.verified,
      AdminDataSubjectRequestStatus.executed => DataRequestStatus.executed,
      AdminDataSubjectRequestStatus.rejected => DataRequestStatus.rejected,
    },
    channel: switch (receivedVia) {
      AdminDataSubjectRequestResponseReceivedVia.email =>
        DataRequestChannel.email,
      AdminDataSubjectRequestResponseReceivedVia.letter =>
        DataRequestChannel.letter,
      AdminDataSubjectRequestResponseReceivedVia.phoneCall =>
        DataRequestChannel.phoneCall,
      AdminDataSubjectRequestResponseReceivedVia.other =>
        DataRequestChannel.other,
    },
    receivedAt: receivedAt,
    note: note,
    verificationExpiresAt: verificationExpiresAt,
    verifiedAt: verifiedAt,
    executedAt: executedAt,
    dueOn: dueOn,
    exportId: exportId,
    deletionId: deletionId,
    createdBy: createdBy.displayName,
    createdAt: createdAt,
  );
}

extension DataRequestPageMapper on AdminDataSubjectRequestPageResponse {
  DataRequestPage toEntity() => DataRequestPage(
    requests: [for (final item in items) item.toEntity()],
    page: pagination.page,
    totalPages: pagination.totalPages,
    totalItems: pagination.totalItems,
  );
}
