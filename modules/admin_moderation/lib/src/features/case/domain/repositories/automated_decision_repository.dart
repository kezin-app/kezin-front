import 'package:admin_moderation/src/features/case/domain/entities/automated_decision.dart';
import 'package:core/core.dart';

abstract class AutomatedDecisionRepository {
  /// `admin_reports_list_automated_decisions` for [userId], newest first.
  FutureEither<List<AutomatedDecision>> listForUser(String userId);
}
