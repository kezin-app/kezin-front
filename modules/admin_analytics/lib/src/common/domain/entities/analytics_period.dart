import 'package:equatable/equatable.dart';

/// The days a metrics or counter screen reads, Asia/Almaty calendar days,
/// both inclusive (BRQ-13 S8 step 1). The server checks the range
/// (`ANALYTICS_RANGE_INVALID`); the client only refuses a start after the
/// end before any request.
class AnalyticsPeriod extends Equatable {
  const AnalyticsPeriod({required this.from, required this.to});

  /// The last [days] days up to and including [today].
  factory AnalyticsPeriod.lastDays(DateTime today, int days) {
    final end = DateTime(today.year, today.month, today.day);
    return AnalyticsPeriod(
      from: DateTime(end.year, end.month, end.day - (days - 1)),
      to: end,
    );
  }

  /// Dates without a time of day.
  final DateTime from;
  final DateTime to;

  bool get isValid => !from.isAfter(to);

  /// `YYYY-MM-DD`, as the contract's `from` query parameter.
  String get fromParam => dateParam(from);

  /// `YYYY-MM-DD`, as the contract's `to` query parameter.
  String get toParam => dateParam(to);

  static String dateParam(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';

  @override
  List<Object?> get props => [from, to];
}
