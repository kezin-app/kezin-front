import 'dart:async';

import 'package:client_events/src/common/config/constants/client_events_names.dart';
import 'package:client_events/src/common/invitations/domain/entities/share_payload.dart';
import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:client_events/src/common/invitations/domain/repositories/system_share.dart';
import 'package:client_events/src/features/event_page/domain/entities/share_outcome.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ShareEventParams extends Equatable {
  const ShareEventParams({
    required this.eventId,
    required this.title,
    required this.isGuest,
    required this.languageCode,
    this.categoryId,
    this.eventType,
  });

  final String eventId;
  final String title;

  /// A guest shares the public link without calling the share endpoint
  /// (Q-INVITATIONS-4).
  final bool isGuest;

  /// The interface language, for the public link of a guest.
  final String languageCode;

  /// Anonymous analytics parameters of the event (BRQ-14 R10).
  final String? categoryId;
  final String? eventType;

  @override
  List<Object?> get props => [
    eventId,
    title,
    isGuest,
    languageCode,
    categoryId,
    eventType,
  ];
}

/// Shares an event through the OS share sheet (BRQ-07 S1, R1-R4, A1,
/// AC1-AC4). A signed-in user gets the text from
/// `invitations_get_share_payload` (a Public Event: the permanent public
/// link; a Private Event: the current private link, never the address). A
/// guest shares the public link of the event. A Private Event without a link
/// opens no sheet. The app sends nothing itself; opening the sheet is counted
/// as the anonymous `share_opened` counter (BRQ-14 AC13).
@lazySingleton
class ShareEventUseCase extends UseCase<ShareOutcome, ShareEventParams> {
  ShareEventUseCase(
    this._repository,
    this._share,
    @Named(publicWebUrlName) this._publicWebUrl,
  );

  final InvitationRepository _repository;
  final SystemShare _share;

  /// The public web address of events: `/{lang}/e/{eventId}`
  /// (Q-INVITATIONS-2).
  final String _publicWebUrl;

  @override
  FutureEither<ShareOutcome> call(ShareEventParams params) async {
    if (params.isGuest) {
      final url = '$_publicWebUrl/${params.languageCode}/e/${params.eventId}';
      return _open(
        params,
        text: '${params.title}\n$url',
        subject: params.title,
      );
    }
    final result = await _repository.getSharePayload(params.eventId);
    return result.fold<Future<Either<Failure, ShareOutcome>>>(
      (failure) async => Left(failure),
      (payload) => _afterPayload(params, payload),
    );
  }

  Future<Either<Failure, ShareOutcome>> _afterPayload(
    ShareEventParams params,
    SharePayload payload,
  ) async {
    if (!payload.hasLink) {
      return Right(ShareNeedsLink(canManageLink: payload.canManageLink));
    }
    return _open(params, text: payload.text, subject: payload.subject);
  }

  /// A sheet that cannot open is the failure of the share; nothing is
  /// counted then.
  Future<Either<Failure, ShareOutcome>> _open(
    ShareEventParams params, {
    required String text,
    required String subject,
  }) async {
    final opened = await _share.share(text: text, subject: subject);
    final failure = opened.fold<Failure?>((failure) => failure, (_) => null);
    if (failure != null) return Left(failure);
    unawaited(
      Analytics.track(
        ProductAnalyticsEvent(
          ProductAnalyticsName.shareOpened,
          categoryId: params.categoryId,
          eventType: params.eventType,
        ),
      ),
    );
    return const Right(ShareOpened());
  }
}
