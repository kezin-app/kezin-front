import 'package:client_plans/src/features/my_events/domain/entities/plan_item.dart';
import 'package:client_plans/src/features/my_events/domain/repositories/plans_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class LoadMyEventsParams extends Equatable {
  const LoadMyEventsParams(this.section, this.ownerId);

  final PlanSection section;

  /// The signed-in user, whose Draft on this device joins the upcoming list.
  final String ownerId;

  @override
  List<Object?> get props => [section, ownerId];
}

/// Loads one list of My events (BRQ-08 S1, A9). The upcoming list gets the
/// Draft kept on this device first (BRQ-04 S1.3, A18), and is sorted by start
/// time (a Draft without a start goes last). When the network fails the last
/// list of the session is returned with `fromCache` set; a refusal of the
/// server, or no cache, stays a failure.
@lazySingleton
class LoadMyEventsUseCase extends UseCase<MyEventsList, LoadMyEventsParams> {
  LoadMyEventsUseCase(this._repository, this._drafts);

  final PlansRepository _repository;
  final MyEventDraftsSource _drafts;

  @override
  FutureEither<MyEventsList> call(LoadMyEventsParams params) async {
    final result = await _repository.listMyEvents(params.section);
    final offline = result.fold(
      (failure) => failure is NoConnectionFailure || failure is TimeoutFailure,
      (_) => false,
    );
    if (offline) {
      final cached = _repository.cached(params.section).getOrElse(() => null);
      if (cached != null) {
        return Right(
          MyEventsList(
            items: await _withDraft(params, cached),
            fromCache: true,
          ),
        );
      }
    }
    return result.fold<Future<Either<Failure, MyEventsList>>>(
      (failure) async => Left(failure),
      (items) async =>
          Right(MyEventsList(items: await _withDraft(params, items))),
    );
  }

  Future<List<PlanItem>> _withDraft(
    LoadMyEventsParams params,
    List<PlanItem> items,
  ) async {
    if (params.section != PlanSection.upcoming) return items;
    final draft = await _drafts.read(params.ownerId);
    final all = [
      ...items.where((item) => !item.isDeviceDraft),
      if (draft != null)
        PlanItem.deviceDraft(title: draft.title, startAt: draft.startAt),
    ];
    final timed = all.where((item) => item.startAt != null).toList()
      ..sort(
        (a, b) =>
            (a.startAt ?? DateTime(0)).compareTo(b.startAt ?? DateTime(0)),
      );
    return [...timed, ...all.where((item) => item.startAt == null)];
  }
}
