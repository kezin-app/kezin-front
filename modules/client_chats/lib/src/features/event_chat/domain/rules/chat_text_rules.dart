/// The rules of the text a member writes (BRQ-09 R2, A5).
abstract final class ChatTextRules {
  /// The longest message, counted after trimming.
  static const int maxLength = 2000;

  /// The counter shows from this length, before the limit is reached.
  static const int counterFrom = 1800;

  static String normalize(String text) => text.trim();

  static bool isSendable(String text) {
    final length = normalize(text).length;
    return length > 0 && length <= maxLength;
  }

  static bool isTooLong(String text) => normalize(text).length > maxLength;

  static bool showsCounter(String text) =>
      normalize(text).length >= counterFrom;
}
