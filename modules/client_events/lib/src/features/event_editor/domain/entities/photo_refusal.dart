/// Why a photo is not accepted (BRQ-04 R7, A17).
enum PhotoRefusal {
  /// Over 10 MB.
  tooLarge,

  /// Not JPEG, PNG or HEIC.
  unsupportedFormat,

  /// The content check could not read it or rejected it.
  unreadable,

  /// Any other failure; the photo can be added again.
  failed,
}
