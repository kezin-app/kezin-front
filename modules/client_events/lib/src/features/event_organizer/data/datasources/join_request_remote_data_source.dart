import 'package:client_events/src/features/event_organizer/data/api/event_requests/kezin_event_requests_api.dart';
import 'package:injectable/injectable.dart';

/// The join request operations of the generated `/v1` client.
abstract interface class JoinRequestRemoteDataSource {
  Future<JoinRequestPage> list(String eventId);

  Future<RequestDecision> approve(String eventId, String participationId);

  Future<RequestDecision> decline(String eventId, String participationId);
}

@Singleton(as: JoinRequestRemoteDataSource)
class JoinRequestRemoteDataSourceImpl implements JoinRequestRemoteDataSource {
  JoinRequestRemoteDataSourceImpl(this._api);

  final KezinEventRequestsApi _api;

  @override
  Future<JoinRequestPage> list(String eventId) => _api.participations
      .participationsListJoinRequests(eventId: eventId, limit: 100);

  @override
  Future<RequestDecision> approve(String eventId, String participationId) =>
      _api.participations.participationsApproveJoinRequest(
        eventId: eventId,
        participationId: participationId,
      );

  @override
  Future<RequestDecision> decline(String eventId, String participationId) =>
      _api.participations.participationsDeclineJoinRequest(
        eventId: eventId,
        participationId: participationId,
      );
}
