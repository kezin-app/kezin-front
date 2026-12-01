import 'package:equatable/equatable.dart';

/// A curated text in the three languages (`AdminPlaceText`): Russian is the
/// base, Kazakh and English are optional (Q-PLACES-1). An empty string means
/// the language has no text; nothing is translated by machine.
class PlaceText extends Equatable {
  const PlaceText({this.ru = '', this.kk = '', this.en = ''});

  static const empty = PlaceText();

  final String ru;
  final String kk;
  final String en;

  /// Whether no language has any text.
  bool get isEmpty =>
      ru.trim().isEmpty && kk.trim().isEmpty && en.trim().isEmpty;

  /// The texts without the spaces around them.
  PlaceText get trimmed =>
      PlaceText(ru: ru.trim(), kk: kk.trim(), en: en.trim());

  @override
  List<Object?> get props => [ru, kk, en];
}
