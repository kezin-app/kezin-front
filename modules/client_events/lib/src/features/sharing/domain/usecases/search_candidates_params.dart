import 'package:equatable/equatable.dart';

class SearchCandidatesParams extends Equatable {
  const SearchCandidatesParams(this.eventId, this.query);

  final String eventId;
  final String query;

  @override
  List<Object?> get props => [eventId, query];
}
