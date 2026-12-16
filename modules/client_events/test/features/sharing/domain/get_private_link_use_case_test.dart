import 'package:client_events/src/common/invitations/domain/entities/private_link.dart';
import 'package:client_events/src/common/invitations/domain/failures/invitation_failure.dart';
import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:client_events/src/features/sharing/domain/usecases/get_private_link_use_case.dart';
import 'package:client_events/src/features/sharing/domain/usecases/private_link_params.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements InvitationRepository {}

void main() {
  final repository = _MockRepository();
  final useCase = GetPrivateLinkUseCase(repository);
  final link = PrivateLink(
    url: 'https://example.test/i/token',
    usesCount: 0,
    validUntil: DateTime.utc(2026, 12, 20),
  );

  test('a link is returned', () async {
    when(
      () => repository.getPrivateLink('e-1'),
    ).thenAnswer((_) async => Right(link));
    final result = await useCase(const PrivateLinkParams('e-1'));
    expect(result, Right<Failure, PrivateLink?>(link));
  });

  test('no active link is an answer, not a failure', () async {
    when(() => repository.getPrivateLink('e-1')).thenAnswer(
      (_) async => const Left(
        InvitationFailure(
          reason: InvitationFailureReason.linkNotFound,
          source: 'test',
        ),
      ),
    );
    final result = await useCase(const PrivateLinkParams('e-1'));
    expect(result, const Right<Failure, PrivateLink?>(null));
  });

  test('any other refusal stays a failure', () async {
    const failure = InvitationFailure(
      reason: InvitationFailureReason.notOrganizer,
      source: 'test',
    );
    when(
      () => repository.getPrivateLink('e-1'),
    ).thenAnswer((_) async => const Left(failure));
    final result = await useCase(const PrivateLinkParams('e-1'));
    expect(result, const Left<Failure, PrivateLink?>(failure));
  });
}
