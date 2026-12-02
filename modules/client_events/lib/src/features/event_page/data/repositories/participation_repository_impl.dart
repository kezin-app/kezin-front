import 'package:client_events/src/common/participation/data/api/kezin_participation_api.dart'
    as api;
import 'package:client_events/src/features/event_page/data/datasources/participation_remote_data_source.dart';
import 'package:client_events/src/features/event_page/data/mappers/participation_failure_mapper.dart';
import 'package:client_events/src/features/event_page/data/mappers/participation_mapper.dart';
import 'package:client_events/src/features/event_page/domain/entities/my_participation.dart';
import 'package:client_events/src/features/event_page/domain/entities/user_gender.dart';
import 'package:client_events/src/features/event_page/domain/repositories/participation_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: ParticipationRepository)
class ParticipationRepositoryImpl implements ParticipationRepository {
  ParticipationRepositoryImpl(this._remote);

  final ParticipationRemoteDataSource _remote;

  @override
  FutureEither<MyParticipation> getMine(String eventId) =>
      _call('getMine', () => _remote.getMine(eventId));

  @override
  FutureEither<MyParticipation> join(
    String eventId, {
    required String idempotencyKey,
  }) => _call(
    'join',
    () => _remote.join(eventId, idempotencyKey: idempotencyKey),
  );

  @override
  FutureEither<MyParticipation> cancelJoinRequest(String eventId) =>
      _call('cancelJoinRequest', () => _remote.cancelJoinRequest(eventId));

  @override
  FutureEither<MyParticipation> joinWaitlist(String eventId) =>
      _call('joinWaitlist', () => _remote.joinWaitlist(eventId));

  @override
  FutureEither<MyParticipation> leaveWaitlist(String eventId) =>
      _call('leaveWaitlist', () => _remote.leaveWaitlist(eventId));

  @override
  FutureEither<MyParticipation> leave(String eventId) =>
      _call('leave', () => _remote.leave(eventId));

  @override
  FutureEither<MyParticipation> confirmAttendance(String eventId) =>
      _call('confirmAttendance', () => _remote.confirmAttendance(eventId));

  @override
  FutureEither<Unit> declareGender(UserGender gender) async {
    try {
      await _remote.declareGender(switch (gender) {
        UserGender.female => api.UserGenderUpdateRequestGender.female,
        UserGender.male => api.UserGenderUpdateRequestGender.male,
      });
      return const Right(unit);
    } on Object catch (error) {
      return Left(await _failure(error, 'declareGender'));
    }
  }

  Future<Either<Failure, MyParticipation>> _call(
    String operation,
    Future<api.ParticipationMeResponse> Function() request,
  ) async {
    try {
      return Right((await request()).toEntity());
    } on Object catch (error) {
      return Left(await _failure(error, operation));
    }
  }

  Future<Failure> _failure(Object error, String operation) async {
    if (error is Exception) {
      final failure = await error.toFailure(source: '$runtimeType.$operation');
      return failure.toParticipationFailure();
    }
    // A response that does not match the contract (generated decoders throw
    // errors, not exceptions).
    return InvalidResponseFailure(source: '$runtimeType.$operation');
  }
}
