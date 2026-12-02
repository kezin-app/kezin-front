import 'package:client_events/src/common/invitations/data/api/kezin_invitations_api.dart'
    as api;
import 'package:client_events/src/common/invitations/data/datasources/invitation_remote_data_source.dart';
import 'package:client_events/src/common/invitations/data/mappers/invitation_failure_mapper.dart';
import 'package:client_events/src/common/invitations/data/mappers/invitation_mapper.dart';
import 'package:client_events/src/common/invitations/domain/entities/invitation_candidate.dart';
import 'package:client_events/src/common/invitations/domain/entities/invitation_quota.dart';
import 'package:client_events/src/common/invitations/domain/entities/private_link.dart';
import 'package:client_events/src/common/invitations/domain/entities/private_link_preview.dart';
import 'package:client_events/src/common/invitations/domain/entities/received_invitation.dart';
import 'package:client_events/src/common/invitations/domain/entities/share_payload.dart';
import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: InvitationRepository)
class InvitationRepositoryImpl implements InvitationRepository {
  InvitationRepositoryImpl(this._remote);

  final InvitationRemoteDataSource _remote;

  @override
  FutureEither<PrivateLink> getPrivateLink(String eventId) =>
      _call('getPrivateLink', () async {
        return (await _remote.getPrivateLink(eventId)).toEntity();
      });

  @override
  FutureEither<PrivateLink> createPrivateLink(
    String eventId,
    PrivateLinkLimits limits,
  ) => _call('createPrivateLink', () async {
    final body = api.InvitationPrivateLinkCreateRequest(
      expiresAt: limits.expiresAt,
      maxUses: limits.maxUses,
    );
    return (await _remote.createPrivateLink(eventId, body)).toEntity();
  });

  @override
  FutureEither<PrivateLink> updatePrivateLink(
    String eventId,
    PrivateLinkLimits limits,
  ) => _call('updatePrivateLink', () async {
    final body = api.InvitationPrivateLinkUpdateRequest(
      expiresAt: limits.expiresAt,
      maxUses: limits.maxUses,
    );
    return (await _remote.updatePrivateLink(eventId, body)).toEntity();
  });

  @override
  FutureEither<PrivateLink> regeneratePrivateLink(String eventId) =>
      _call('regeneratePrivateLink', () async {
        return (await _remote.regeneratePrivateLink(eventId)).toEntity();
      });

  @override
  FutureEither<Unit> revokePrivateLink(String eventId) =>
      _call('revokePrivateLink', () async {
        await _remote.revokePrivateLink(eventId);
        return unit;
      });

  @override
  FutureEither<SharePayload> getSharePayload(String eventId) =>
      _call('getSharePayload', () async {
        return (await _remote.getSharePayload(eventId)).toEntity();
      });

  @override
  FutureEither<PrivateLinkPreview> previewPrivateLink(String token) =>
      _call('previewPrivateLink', () async {
        return (await _remote.previewPrivateLink(token)).toEntity();
      });

  @override
  FutureEither<PrivateLinkRedemption> redeemPrivateLink(String token) =>
      _call('redeemPrivateLink', () async {
        return (await _remote.redeemPrivateLink(token)).toEntity();
      });

  @override
  FutureEither<List<InvitationCandidate>> searchCandidates(
    String eventId,
    String query,
  ) => _call('searchCandidates', () async {
    final page = await _remote.searchCandidates(eventId, query);
    return [for (final item in page.items) item.toEntity()];
  });

  @override
  FutureEither<InvitationSendResult> sendInvitations(
    String eventId,
    List<String> recipientUserIds,
  ) => _call('sendInvitations', () async {
    return (await _remote.sendInvitations(
      eventId,
      recipientUserIds,
    )).toEntity();
  });

  @override
  FutureEither<InvitationQuota> getQuota() => _call('getQuota', () async {
    return (await _remote.getQuota()).toEntity();
  });

  @override
  FutureEither<List<ReceivedInvitation>> listReceived(String eventId) =>
      _call('listReceived', () async {
        final page = await _remote.listReceived(eventId);
        return [for (final item in page.items) item.toEntity()];
      });

  @override
  FutureEither<Unit> declineInvitation(String invitationId) =>
      _call('declineInvitation', () async {
        await _remote.declineInvitation(invitationId);
        return unit;
      });

  @override
  FutureEither<String> reportInvitationSpam(
    String invitationId, {
    required String idempotencyKey,
  }) => _call('reportInvitationSpam', () async {
    final created = await _remote.reportInvitationSpam(
      invitationId,
      idempotencyKey: idempotencyKey,
    );
    return created.caseNumber;
  });

  Future<Either<Failure, T>> _call<T>(
    String operation,
    Future<T> Function() request,
  ) async {
    try {
      return Right(await request());
    } on Object catch (error) {
      if (error is Exception) {
        final failure = await error.toFailure(
          source: '$runtimeType.$operation',
        );
        return Left(failure.toInvitationFailure());
      }
      // A response that does not match the contract (generated decoders
      // throw errors, not exceptions).
      return Left(InvalidResponseFailure(source: '$runtimeType.$operation'));
    }
  }
}
