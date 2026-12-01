import 'package:equatable/equatable.dart';

/// The event type of a filter (BRQ-13 S8 step 2).
enum AnalyticsEventType { public, private }

/// The client platform of a counter (BRQ-14 S4).
enum AnalyticsPlatform { ios, android, web }

/// A category an event or a counter belongs to, with its name in the
/// interface language.
class AnalyticsCategory extends Equatable {
  const AnalyticsCategory({required this.id, required this.name});

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}
