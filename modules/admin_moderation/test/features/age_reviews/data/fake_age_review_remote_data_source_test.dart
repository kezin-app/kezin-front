import 'package:admin_api/admin_api.dart';
import 'package:admin_test_support/src/admin_moderation/features/age_reviews/data/datasources/fake_age_review_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/admin_navigation.dart';

String? _errorCode(Object? body) {
  if (body is! Map<String, Object?>) return null;
  final details = body['details'];
  return details is Map<String, Object?>
      ? details['error_code'] as String?
      : null;
}

AdminAgeReviewDecisionRequest _decision(
  AdminAgeReviewDecisionRequestDecision decision, {
  String note = 'Same phone number.',
}) => AdminAgeReviewDecisionRequest(decision: decision, note: note);

class _Session implements AdminStaffSessionContract {
  @override
  AdminCurrentStaff? get currentStaff => const AdminCurrentStaff(
    userId: 'staff-7',
    email: 'a@example.test',
    displayName: 'Aigerim',
    role: AdminStaffRole.moderator,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final now = DateTime.utc(2026, 11, 27, 10);
  late FakeAgeReviewRemoteDataSource source;

  setUp(() {
    source = FakeAgeReviewRemoteDataSource.withClock(() => now, _Session());
  });

  Future<void> expectStatus(Future<Object?> call, int status, String code) =>
      expectLater(
        call,
        throwsA(
          isA<DioException>()
              .having((e) => e.response?.statusCode, 'status', status)
              .having((e) => _errorCode(e.response?.data), 'code', code),
        ),
      );

  test('lists the reviews newest first', () async {
    final page = await source.list(pageNumber: 1, limit: 20);

    expect(page.items, hasLength(4));
    expect(
      page.items.first.reviewId,
      FakeAgeReviewRemoteDataSource.openReviewId,
    );
    final times = [for (final item in page.items) item.createdAt];
    expect([...times]..sort((a, b) => b.compareTo(a)), times);
    expect(page.pagination.totalItems, 4);
  });

  test('a status narrows the list and paging follows the limit', () async {
    final open = await source.list(
      pageNumber: 1,
      limit: 20,
      status: AdminUsersListAgeReviewsStatus.open,
    );
    expect(
      open.items.every((r) => r.status == AdminAgeReviewStatus.open),
      isTrue,
    );
    expect(open.items, hasLength(3));

    final second = await source.list(pageNumber: 2, limit: 2);
    expect(second.pagination.totalPages, 2);
    expect(second.items, hasLength(2));
    expect(second.pagination.hasPrevious, isTrue);
  });

  test(
    'Allow registration decides the review and records who and why',
    () async {
      final decided = await source.decide(
        reviewId: FakeAgeReviewRemoteDataSource.openReviewId,
        body: _decision(AdminAgeReviewDecisionRequestDecision.allowed),
      );

      expect(decided.status, AdminAgeReviewStatus.allowed);
      expect(decided.decidedBy?.displayName, 'Aigerim');
      expect(decided.decisionNote, 'Same phone number.');
      expect(decided.decidedAt, now);
      final listed = await source.list(
        pageNumber: 1,
        limit: 20,
        status: AdminUsersListAgeReviewsStatus.allowed,
      );
      expect(listed.items.single.reviewId, decided.reviewId);
    },
  );

  test('Keep refusal decides the review as refused', () async {
    final decided = await source.decide(
      reviewId: 'age-review-2',
      body: _decision(AdminAgeReviewDecisionRequestDecision.refused),
    );

    expect(decided.status, AdminAgeReviewStatus.refused);
  });

  test('a review that was decided cannot be decided again', () async {
    await source.decide(
      reviewId: FakeAgeReviewRemoteDataSource.openReviewId,
      body: _decision(AdminAgeReviewDecisionRequestDecision.refused),
    );

    await expectStatus(
      source.decide(
        reviewId: FakeAgeReviewRemoteDataSource.openReviewId,
        body: _decision(AdminAgeReviewDecisionRequestDecision.allowed),
      ),
      409,
      'ADMIN_AGE_REVIEW_ALREADY_DECIDED',
    );
    // The seeded decided review is decided too.
    await expectStatus(
      source.decide(
        reviewId: 'age-review-4',
        body: _decision(AdminAgeReviewDecisionRequestDecision.allowed),
      ),
      409,
      'ADMIN_AGE_REVIEW_ALREADY_DECIDED',
    );
  });

  test('an unknown review is not found and a short note is refused', () async {
    await expectStatus(
      source.decide(
        reviewId: 'nope',
        body: _decision(AdminAgeReviewDecisionRequestDecision.allowed),
      ),
      404,
      'ADMIN_AGE_REVIEW_NOT_FOUND',
    );
    await expectStatus(
      source.decide(
        reviewId: FakeAgeReviewRemoteDataSource.openReviewId,
        body: _decision(
          AdminAgeReviewDecisionRequestDecision.allowed,
          note: 'no',
        ),
      ),
      422,
      'VALIDATION_ERROR',
    );
  });
}
