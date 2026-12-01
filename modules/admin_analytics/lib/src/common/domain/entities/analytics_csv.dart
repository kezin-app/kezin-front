import 'package:equatable/equatable.dart';

/// A file the browser saves: a CSV with a header row (BRQ-13 R14).
class AnalyticsCsv extends Equatable {
  const AnalyticsCsv({required this.fileName, required this.content});

  final String fileName;
  final String content;

  @override
  List<Object?> get props => [fileName, content];
}
