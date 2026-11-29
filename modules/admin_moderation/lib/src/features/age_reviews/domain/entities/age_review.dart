import 'package:equatable/equatable.dart';

/// Where a re-registration attempt with another date of birth stands
/// (BRQ-01 A14, AC10).
enum AgeReviewStatus { open, refused, allowed }

/// What a moderator decides: keep the refusal (the 30-day flag stays) or
/// allow the registration (the flag is lifted; Q-USERS-1).
enum AgeReviewDecision { refused, allowed }

/// A retry to register with another date of birth while the identity is
/// flagged. The dates are shown to staff only (BRQ-01 A14); the server erases
/// them 30 days after the decision.
class AgeReview extends Equatable {
  const AgeReview({
    required this.reviewId,
    required this.status,
    required this.firstDateOfBirth,
    required this.attemptedDateOfBirth,
    required this.flaggedUntil,
    required this.createdAt,
    this.decidedAt,
    this.decidedByName,
    this.decisionNote,
  });

  final String reviewId;
  final AgeReviewStatus status;

  /// Calendar dates as the server sends them (`YYYY-MM-DD`), or null once
  /// erased.
  final String? firstDateOfBirth;
  final String? attemptedDateOfBirth;
  final DateTime flaggedUntil;
  final DateTime createdAt;
  final DateTime? decidedAt;
  final String? decidedByName;
  final String? decisionNote;

  bool get isOpen => status == AgeReviewStatus.open;

  @override
  List<Object?> get props => [
    reviewId,
    status,
    firstDateOfBirth,
    attemptedDateOfBirth,
    flaggedUntil,
    createdAt,
    decidedAt,
    decidedByName,
    decisionNote,
  ];
}

/// One page of age reviews, with what the signed-in role may do.
class AgeReviewPage extends Equatable {
  const AgeReviewPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalItems,
    this.canDecide = false,
  });

  final List<AgeReview> items;

  /// 1-based.
  final int page;
  final int totalPages;
  final int totalItems;

  /// False for Support, who reads the list only (BRQ-13 4.2).
  final bool canDecide;

  AgeReviewPage withCanDecide({required bool canDecide}) => AgeReviewPage(
    items: items,
    page: page,
    totalPages: totalPages,
    totalItems: totalItems,
    canDecide: canDecide,
  );

  @override
  List<Object?> get props => [items, page, totalPages, totalItems, canDecide];
}

/// A moderator's decision on one review.
class AgeReviewDecisionRequest extends Equatable {
  const AgeReviewDecisionRequest({
    required this.reviewId,
    required this.decision,
    required this.note,
  });

  final String reviewId;
  final AgeReviewDecision decision;
  final String note;

  @override
  List<Object?> get props => [reviewId, decision, note];
}

/// The limits of the note of a decision (`AdminAgeReviewDecisionRequest`).
abstract final class AgeReviewRules {
  static const noteMinLength = 5;
  static const noteMaxLength = 500;
  static const pageSize = 20;
}
