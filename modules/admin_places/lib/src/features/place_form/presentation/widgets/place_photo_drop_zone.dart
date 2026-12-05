import 'dart:async';

import 'package:admin_places/src/features/place_form/domain/entities/place_photo_file.dart';
import 'package:admin_places/src/features/place_form/domain/services/place_photo_drop_source.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Follows the file drops over the photo area: [builder] gets whether a file
/// is dragged over it (the `dragOver` of the upload component), and [onDrop]
/// gets the file dropped on it. The drops come from the
/// [PlacePhotoDropSource] of the screen.
class PlacePhotoDropZone extends StatefulWidget {
  const PlacePhotoDropZone({
    required this.builder,
    required this.onDrop,
    super.key,
  });

  final Widget Function(BuildContext context, {required bool dragOver}) builder;
  final ValueChanged<PlacePhotoFile> onDrop;

  @override
  State<PlacePhotoDropZone> createState() => _PlacePhotoDropZoneState();
}

class _PlacePhotoDropZoneState extends State<PlacePhotoDropZone> {
  StreamSubscription<Either<Failure, PlacePhotoDropEvent>>? _subscription;
  bool _dragOver = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    unawaited(_subscription?.cancel());
    // A platform error leaves the area as it is; choosing a file still works.
    _subscription = context.read<PlacePhotoDropSource>().events.listen(
      (result) => result.fold((_) {}, _onEvent),
    );
  }

  void _onEvent(PlacePhotoDropEvent event) {
    switch (event) {
      case PlacePhotoDragEnteredEvent():
        setState(() => _dragOver = true);
      case PlacePhotoDragLeftEvent():
        setState(() => _dragOver = false);
      case PlacePhotoDroppedEvent(:final file):
        setState(() => _dragOver = false);
        widget.onDrop(file);
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, dragOver: _dragOver);
}
