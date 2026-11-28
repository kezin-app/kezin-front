import 'package:shared/src/navigation/client_route_contract.dart';

/// Opens the appeal of a moderation decision (BRQ-01 A19, BRQ-11).
///
/// The restricted-account state asks for it; the appeal flow (Epic 111,
/// Story 111.6) registers the opener. Until then the client app shows a
/// "coming soon" message.
class AppealRouteContract extends ClientRouteContract {
  const AppealRouteContract({required this.appealCaseId});

  /// The moderation decision to appeal.
  final String appealCaseId;

  @override
  List<Object?> get props => [appealCaseId];
}
