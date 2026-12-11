import 'package:client_events/src/features/event_editor/domain/entities/photo_source.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/event_photo_picker.dart';
import 'package:client_events/src/features/event_editor/domain/repositories/photo_access_prompt_repository.dart';
import 'package:client_events/src/features/event_editor/domain/rules/event_draft_rules.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class PickEventPhotosParams extends Equatable {
  const PickEventPhotosParams({
    required this.source,
    required this.taken,
    this.explained = false,
  });

  final PhotoSource source;

  /// The Organizer has just read why the access is asked and allowed it.
  final bool explained;

  /// The places already taken: photos of the Draft and uploads in the list.
  final int taken;

  @override
  List<Object?> get props => [source, taken, explained];
}

/// What "Take a photo" or "Choose from the gallery" ended with.
class PhotoPick extends Equatable {
  const PhotoPick.files(this.files) : needsExplanation = false;

  const PhotoPick.needsExplanation()
    : files = const [],
      needsExplanation = true;

  final List<AppPickedFile> files;

  /// The first use of this source: the editor says why the access is asked
  /// before the device asks for it.
  final bool needsExplanation;

  @override
  List<Object?> get props => [files, needsExplanation];
}

/// Opens the camera or the device picker for the places still free: an
/// event has up to 5 photos (BRQ-04 R7). The first time a source is used the
/// answer asks for the explanation instead; once it was read
/// ([PickEventPhotosParams.explained]) that is remembered on the device.
@lazySingleton
class PickEventPhotosUseCase extends UseCase<PhotoPick, PickEventPhotosParams> {
  PickEventPhotosUseCase(this._picker, this._prompts);

  final EventPhotoPicker _picker;
  final PhotoAccessPromptRepository _prompts;

  @override
  FutureEither<PhotoPick> call(PickEventPhotosParams params) async {
    final free = EventDraftRules.photoMax - params.taken;
    if (free <= 0) return const Right(PhotoPick.files([]));
    if (params.explained) {
      await _prompts.markShown(params.source);
    } else {
      final shown = (await _prompts.wasShown(
        params.source,
      )).getOrElse(() => true);
      if (!shown) return const Right(PhotoPick.needsExplanation());
    }
    final picked = await _picker.pick(params.source, free);
    return picked.map((files) => PhotoPick.files(files.take(free).toList()));
  }
}
