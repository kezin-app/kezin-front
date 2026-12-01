import 'package:equatable/equatable.dart';

final class ListDataRequestsParams extends Equatable {
  const ListDataRequestsParams({required this.userId, this.page = 1});

  final String userId;
  final int page;

  @override
  List<Object?> get props => [userId, page];
}
