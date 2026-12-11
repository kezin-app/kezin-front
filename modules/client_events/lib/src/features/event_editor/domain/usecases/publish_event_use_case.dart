import 'dart:async';

import 'package:client_events/src/features/event_editor/domain/entities/event_draft.dart';
import 'package:client_events/src/features/event_editor/domain/entities/publish_result.dart';
import 'package:client_events/src/features/event_editor/domain/failures/event_draft_invalid_failure.dart';
import 'package:client_events/src/features/event_editor/domain/failures/publish_declined_failure.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_publish_repository.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class PublishEventParams extends Equatable {
  const PublishEventParams({
    required this.ownerId,
    required this.draft,
    required this.languageCode,
    this.now,
  });

  final String ownerId;
  final EventDraft draft;
  final String languageCode;

  /// The instant "in the future" is measured against; the clock by default.
  final DateTime? now;

  @override
  List<Object?> get props => [ownerId, draft, languageCode, now];
}

/// Publishes the Draft (BRQ-04 S1.4-S1.5, FR-011): the rules first, then
/// the checks before a first publication (phone, risk acknowledgment and
/// Organizer Terms, Story 104.1), then `events_create_event`. The Draft is
/// removed from the device only once the server accepted it; every failure
/// keeps it (A2, A21, A24), and a retry carries the same idempotency key,
/// so it never creates a second event. "create" and "publish" are counted
/// anonymously.
@lazySingleton
class PublishEventUseCase extends UseCase<PublishResult, PublishEventParams> {
  PublishEventUseCase(
    this._gate,
    this._catalogs,
    this._publisher,
    this._drafts,
  );

  final BeforeFirstJoinGate _gate;
  final CatalogRepository _catalogs;
  final EventPublishRepository _publisher;
  final EventDraftRepository _drafts;

  @override
  FutureEither<PublishResult> call(PublishEventParams params) async {
    final draft = EventDraftRules.normalize(params.draft);
    final issues = EventDraftRules.validate(
      draft,
      now: params.now ?? DateTime.now().toUtc(),
    );
    if (issues.isNotEmpty) {
      return Left(
        EventDraftInvalidFailure(issues: issues, source: '$runtimeType'),
      );
    }

    final cleared = await _gate.ensure(AcknowledgmentKind.organizer);
    final proceed = cleared.fold((failure) => failure, (ok) => ok);
    if (proceed is Failure) return Left(proceed);
    if (proceed != true) {
      return Left(PublishDeclinedFailure(source: '$runtimeType'));
    }

    final cityId =
        (await _catalogs.cities(
          languageCode: params.languageCode,
        )).fold<String?>(
          (_) => null,
          (cities) => cities.isEmpty
              ? null
              : cities
                    .firstWhere(
                      (city) => city.isDefault,
                      orElse: () => cities.first,
                    )
                    .id,
        );
    if (cityId == null) {
      return Left(UnknownFailure(source: '$runtimeType.city'));
    }

    unawaited(_track(ProductAnalyticsName.create, draft));
    final result = await _publisher.create(draft, cityId: cityId);
    if (result.isRight()) {
      unawaited(_track(ProductAnalyticsName.publish, draft));
      await _drafts.clear(params.ownerId);
    }
    return result;
  }

  Future<void> _track(ProductAnalyticsName name, EventDraft draft) =>
      Analytics.track(
        ProductAnalyticsEvent(
          name,
          categoryId: draft.categoryId,
          eventType: draft.visibility?.wire,
        ),
      );
}
