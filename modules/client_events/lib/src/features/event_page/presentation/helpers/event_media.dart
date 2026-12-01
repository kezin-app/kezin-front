import 'package:client_events/src/features/event_page/domain/entities/event_image.dart';
import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// An event photo or avatar decoded for a [logicalWidth] wide slot; null
/// without an image or with a URL that cannot be resolved.
ImageProvider? eventImageProvider(
  BuildContext context,
  EventImage? image, {
  required double logicalWidth,
}) => image == null
    ? null
    : resolveMediaImage(
        image.url,
        baseUrl: Env.api.url,
        version: image.url,
        maxWidth: mediaDecodeSize(context, logicalWidth),
      );
