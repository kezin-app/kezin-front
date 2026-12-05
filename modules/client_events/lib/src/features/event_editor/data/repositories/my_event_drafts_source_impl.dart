import 'package:client_events/src/features/event_editor/domain/repositories/event_draft_repository.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Lists the Draft kept on this device in My events (BRQ-08 S1, BRQ-04 A18).
/// A blank Draft is not kept, so any Draft read here has content.
@Singleton(as: MyEventDraftsSource)
class MyEventDraftsSourceImpl implements MyEventDraftsSource {
  MyEventDraftsSourceImpl(this._drafts);

  final EventDraftRepository _drafts;

  @override
  Future<MyEventDraft?> read(String ownerId) async {
    final result = await _drafts.read(ownerId);
    return result.fold(
      (_) => null,
      (draft) => draft == null || draft.isBlank
          ? null
          : MyEventDraft(title: draft.title, startAt: draft.startAt),
    );
  }
}
