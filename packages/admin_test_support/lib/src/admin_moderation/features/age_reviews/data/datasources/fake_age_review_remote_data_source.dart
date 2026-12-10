// Test fakes implement data sources that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/features/age_reviews/data/datasources/age_review_remote_data_source.dart';
import 'package:admin_test_support/src/admin_api/testing/fake_admin_api_error.dart';
import 'package:admin_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared/admin_navigation.dart';

/// A seeded test double for the age review operations
/// (tests only). It plays the
/// server: it lists reviews newest first (narrowed by status), refuses a
/// missing review (`ADMIN_AGE_REVIEW_NOT_FOUND`), a review that is no longer
/// open (`ADMIN_AGE_REVIEW_ALREADY_DECIDED`) and a note outside 5 to 500
/// characters (`VALIDATION_ERROR`), and keeps a decision for the session
/// (BRQ-01 A14, AC10; Q-USERS-1).
class FakeAgeReviewRemoteDataSource implements AgeReviewRemoteDataSource {
  FakeAgeReviewRemoteDataSource(AdminStaffSessionContract session)
    : this.withClock(
        DateTime.now,
        session,
        delay: const Duration(milliseconds: 300),
      );

  @visibleForTesting
  FakeAgeReviewRemoteDataSource.withClock(
    this._now,
    this._session, {
    this.delay = Duration.zero,
  }) : _reviews = _seed(_now().toUtc());

  final DateTime Function() _now;
  final AdminStaffSessionContract? _session;
  final Duration delay;
  List<AdminAgeReview> _reviews;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'age_reviews.list';
  static const decideOp = 'age_reviews.decide';

  static const _path = '/v1/admin/age-reviews';
  static const _staffFallback = AdminStaffRef(
    userId: 'fake-staff-moderator',
    displayName: 'Moderator',
    role: AdminUserRole.moderator,
  );

  /// The id of the review a test or the demo can decide twice.
  static const openReviewId = 'age-review-1';

  @override
  Future<AdminAgeReviewPageResponse> list({
    required int pageNumber,
    required int limit,
    AdminUsersListAgeReviewsStatus? status,
  }) async {
    await FakeCallControl.instance.enter(listOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final filtered = [
      for (final review in _reviews)
        if (status == null || review.status.value == status.value) review,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final pages = filtered.isEmpty ? 1 : (filtered.length / limit).ceil();
    final page = pageNumber.clamp(1, pages);
    final start = (page - 1) * limit;
    final items = filtered.skip(start).take(limit).toList();
    return AdminAgeReviewPageResponse(
      items: items,
      pagination: PaginationMeta(
        page: page,
        limit: limit,
        totalItems: filtered.length,
        totalPages: pages,
        hasNext: page < pages,
        hasPrevious: page > 1,
      ),
    );
  }

  @override
  Future<AdminAgeReview> decide({
    required String reviewId,
    required AdminAgeReviewDecisionRequest body,
  }) async {
    await FakeCallControl.instance.enter(decideOp);
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final index = _reviews.indexWhere((review) => review.reviewId == reviewId);
    if (index < 0) throw _error(404, 'ADMIN_AGE_REVIEW_NOT_FOUND');
    final review = _reviews[index];
    if (review.status != AdminAgeReviewStatus.open) {
      throw _error(409, 'ADMIN_AGE_REVIEW_ALREADY_DECIDED');
    }
    final note = body.note.trim();
    if (note.length < 5 || note.length > 500) {
      throw _error(422, 'VALIDATION_ERROR');
    }
    final staff = _session?.currentStaff;
    final decided = AdminAgeReview(
      reviewId: review.reviewId,
      status: body.decision == AdminAgeReviewDecisionRequestDecision.allowed
          ? AdminAgeReviewStatus.allowed
          : AdminAgeReviewStatus.refused,
      firstDateOfBirth: review.firstDateOfBirth,
      attemptedDateOfBirth: review.attemptedDateOfBirth,
      flaggedUntil: review.flaggedUntil,
      createdAt: review.createdAt,
      decidedAt: _now().toUtc(),
      decidedBy: staff == null
          ? _staffFallback
          : AdminStaffRef(
              userId: staff.userId,
              displayName: staff.displayName,
              role: _role(staff.role),
            ),
      decisionNote: note,
    );
    _reviews = [..._reviews]..[index] = decided;
    return decided;
  }

  static AdminUserRole _role(AdminStaffRole role) => switch (role) {
    AdminStaffRole.superAdmin => AdminUserRole.superAdmin,
    AdminStaffRole.admin => AdminUserRole.admin,
    AdminStaffRole.moderator => AdminUserRole.moderator,
    AdminStaffRole.support => AdminUserRole.support,
  };

  DioException _error(int status, String code) => fakeAdminApiError(
    path: _path,
    method: 'POST',
    statusCode: status,
    errorCode: code,
  );

  /// Three open attempts and one refused, newest first by the hour.
  static List<AdminAgeReview> _seed(DateTime now) => [
    AdminAgeReview(
      reviewId: openReviewId,
      status: AdminAgeReviewStatus.open,
      firstDateOfBirth: '2010-03-14',
      attemptedDateOfBirth: '1999-03-14',
      flaggedUntil: now.add(const Duration(days: 22)),
      createdAt: now.subtract(const Duration(hours: 2)),
      decidedAt: null,
      decidedBy: null,
      decisionNote: null,
    ),
    AdminAgeReview(
      reviewId: 'age-review-2',
      status: AdminAgeReviewStatus.open,
      firstDateOfBirth: '2009-11-02',
      attemptedDateOfBirth: '2001-11-02',
      flaggedUntil: now.add(const Duration(days: 9)),
      createdAt: now.subtract(const Duration(days: 1)),
      decidedAt: null,
      decidedBy: null,
      decisionNote: null,
    ),
    AdminAgeReview(
      reviewId: 'age-review-3',
      status: AdminAgeReviewStatus.open,
      firstDateOfBirth: '2008-07-30',
      attemptedDateOfBirth: '2000-07-30',
      flaggedUntil: now.add(const Duration(days: 3)),
      createdAt: now.subtract(const Duration(days: 4)),
      decidedAt: null,
      decidedBy: null,
      decisionNote: null,
    ),
    AdminAgeReview(
      reviewId: 'age-review-4',
      status: AdminAgeReviewStatus.refused,
      firstDateOfBirth: '2011-01-20',
      attemptedDateOfBirth: '2002-01-20',
      flaggedUntil: now.add(const Duration(days: 12)),
      createdAt: now.subtract(const Duration(days: 18)),
      decidedAt: now.subtract(const Duration(days: 17)),
      decidedBy: const AdminStaffRef(
        userId: 'fake-staff-admin',
        displayName: 'Admin',
        role: AdminUserRole.admin,
      ),
      decisionNote: 'Same phone number and the same day and month of birth.',
    ),
  ];
}
