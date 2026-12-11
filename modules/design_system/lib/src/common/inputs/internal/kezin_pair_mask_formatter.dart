import 'package:flutter/services.dart';

/// The mask of the typed `ДД.ММ` date and `ЧЧ:ММ` time: digits only, two
/// pairs, with [separator] written by the mask itself after the second
/// digit. Deleting the separator also deletes the digit before it, so
/// Backspace never gets stuck on it.
class KezinPairMaskFormatter extends TextInputFormatter {
  const KezinPairMaskFormatter(this.separator);

  final String separator;

  /// The length of a complete text: two digits, the separator, two digits.
  static const int completeLength = 5;

  static final RegExp _nonDigits = RegExp('[^0-9]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(_nonDigits, '');
    final deleting = newValue.text.length < oldValue.text.length;
    if (deleting &&
        oldValue.text.endsWith(separator) &&
        !newValue.text.endsWith(separator) &&
        digits.length == 2) {
      digits = digits.substring(0, 1);
    }
    if (digits.length > 4) digits = digits.substring(0, 4);
    final String text;
    if (digits.length < 2) {
      text = digits;
    } else if (digits.length == 2) {
      text = deleting ? digits : '$digits$separator';
    } else {
      text = '${digits.substring(0, 2)}$separator${digits.substring(2)}';
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
