// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/features/event_editor/domain/repositories/event_photo_picker.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The device gallery picker, which the tests cannot drive (`image_picker`
/// is a plugin): [next] is what the Organizer "chooses" on the next open.
class FakeEventPhotoPicker implements EventPhotoPicker {
  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const pickOp = 'event_photo_picker.pick';

  /// The files the next open of the picker answers with.
  List<AppPickedFile> next = const [];

  /// The limit the last open was asked for.
  int? lastLimit;

  /// A JPEG file of [kilobytes] KB.
  static AppPickedFile jpeg(String name, {int kilobytes = 100}) =>
      AppPickedFile(
        bytes: List.filled(kilobytes * 1024, 1),
        filename: name,
        sourcePath: '/tmp/$name',
        contentType: 'image/jpeg',
      );

  @override
  FutureEither<List<AppPickedFile>> pick(int limit) async {
    await FakeCallControl.instance.enter(pickOp);
    lastLimit = limit;
    return Right(next.take(limit).toList());
  }
}
