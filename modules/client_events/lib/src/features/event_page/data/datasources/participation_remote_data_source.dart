import 'package:client_events/src/common/participation/data/api/kezin_participation_api.dart';
import 'package:injectable/injectable.dart';

/// The `participations_*` operations (and the gender update) of the
/// generated `/v1` client.
abstract interface class ParticipationRemoteDataSource {
  Future<ParticipationMeResponse> getMine(String eventId);

  Future<ParticipationMeResponse> join(
    String eventId, {
    required String idempotencyKey,
  });

  Future<ParticipationMeResponse> cancelJoinRequest(String eventId);

  Future<ParticipationMeResponse> joinWaitlist(String eventId);

  Future<ParticipationMeResponse> leaveWaitlist(String eventId);

  Future<ParticipationMeResponse> leave(String eventId);

  Future<ParticipationMeResponse> confirmAttendance(String eventId);

  Future<void> declareGender(UserGenderUpdateRequestGender gender);
}

@Singleton(as: ParticipationRemoteDataSource)
class ParticipationRemoteDataSourceImpl
    implements ParticipationRemoteDataSource {
  ParticipationRemoteDataSourceImpl(this._api);

  final KezinParticipationApi _api;

  @override
  Future<ParticipationMeResponse> getMine(String eventId) =>
      _api.participations.participationsGetMyParticipation(eventId: eventId);

  @override
  Future<ParticipationMeResponse> join(
    String eventId, {
    required String idempotencyKey,
  }) => _api.participations.participationsJoinEvent(
    eventId: eventId,
    idempotencyKey: idempotencyKey,
  );

  @override
  Future<ParticipationMeResponse> cancelJoinRequest(String eventId) =>
      _api.participations.participationsCancelJoinRequest(eventId: eventId);

  @override
  Future<ParticipationMeResponse> joinWaitlist(String eventId) =>
      _api.participations.participationsJoinWaitlist(eventId: eventId);

  @override
  Future<ParticipationMeResponse> leaveWaitlist(String eventId) =>
      _api.participations.participationsLeaveWaitlist(eventId: eventId);

  @override
  Future<ParticipationMeResponse> leave(String eventId) =>
      _api.participations.participationsLeaveEvent(eventId: eventId);

  @override
  Future<ParticipationMeResponse> confirmAttendance(String eventId) =>
      _api.participations.participationsConfirmAttendance(eventId: eventId);

  @override
  Future<void> declareGender(UserGenderUpdateRequestGender gender) async {
    await _api.users.usersUpdateOwnProfile(
      body: UserGenderUpdateRequest(gender: gender),
    );
  }
}
