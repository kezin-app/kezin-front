import 'package:admin_users/src/features/data_requests/domain/entities/data_request.dart';

import 'user_fixtures.dart';

DataRequest requestOf({
  String id = 'r1',
  DataRequestKind kind = DataRequestKind.export,
  DataRequestStatus status = DataRequestStatus.awaitingVerification,
  String? dueOn,
}) => DataRequest(
  requestId: id,
  userId: 'user-1',
  kind: kind,
  status: status,
  channel: DataRequestChannel.email,
  receivedAt: fixtureNow,
  createdBy: 'Admin A.',
  createdAt: fixtureNow,
  dueOn: dueOn,
);

DataRequestPage requestPage(List<DataRequest> requests) => DataRequestPage(
  requests: requests,
  page: 1,
  totalPages: 1,
  totalItems: requests.length,
);
