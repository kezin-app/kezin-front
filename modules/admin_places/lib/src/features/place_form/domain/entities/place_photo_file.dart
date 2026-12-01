import 'package:equatable/equatable.dart';

/// A file chosen or dropped to become a photo of a place.
class PlacePhotoFile extends Equatable {
  const PlacePhotoFile({
    required this.bytes,
    required this.filename,
    this.contentType,
  });

  final List<int> bytes;
  final String filename;

  /// The media type the browser reported, if any.
  final String? contentType;

  int get size => bytes.length;

  @override
  List<Object?> get props => [bytes, filename, contentType];
}

/// What the upload needs from the server to take a file: the media id and
/// where to PUT it (`AdminMediaUploadResponse`).
class PlaceUploadTicket extends Equatable {
  const PlaceUploadTicket({
    required this.mediaId,
    required this.uploadUrl,
    required this.headers,
  });

  final String mediaId;
  final String uploadUrl;
  final Map<String, String> headers;

  @override
  List<Object?> get props => [mediaId, uploadUrl, headers];
}

/// The limits of a place photo (D-24).
abstract final class PlacePhotoRules {
  /// 10 MB.
  static const maxBytes = 10 * 1024 * 1024;

  /// The media types the server takes, with the file extensions that stand
  /// for them.
  static const contentTypes = {
    'image/jpeg': ['jpg', 'jpeg'],
    'image/png': ['png'],
    'image/heic': ['heic'],
  };

  /// The media type of [file]: the one the browser reported when it is
  /// accepted, otherwise the one its extension stands for; null when it is
  /// not a JPEG, PNG or HEIC image.
  static String? contentTypeOf(PlacePhotoFile file) {
    final reported = file.contentType?.toLowerCase();
    if (reported != null && contentTypes.containsKey(reported)) {
      return reported;
    }
    final dot = file.filename.lastIndexOf('.');
    if (dot < 0) return null;
    final extension = file.filename.substring(dot + 1).toLowerCase();
    for (final entry in contentTypes.entries) {
      if (entry.value.contains(extension)) return entry.key;
    }
    return null;
  }
}
