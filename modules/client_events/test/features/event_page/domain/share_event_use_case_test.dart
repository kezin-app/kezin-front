import 'package:client_events/src/common/invitations/domain/entities/share_payload.dart';
import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:client_events/src/common/invitations/domain/repositories/system_share.dart';
import 'package:client_events/src/features/event_page/domain/entities/share_outcome.dart';
import 'package:client_events/src/features/event_page/domain/usecases/share_event_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements InvitationRepository {}

class _MockShare extends Mock implements SystemShare {}

void main() {
  late _MockRepository repository;
  late _MockShare share;
  late ShareEventUseCase useCase;

  ShareEventParams params({required bool isGuest}) => ShareEventParams(
    eventId: 'e-1',
    title: 'Chess in the park',
    isGuest: isGuest,
    languageCode: 'kk',
  );

  setUp(() {
    repository = _MockRepository();
    share = _MockShare();
    useCase = ShareEventUseCase(repository, share, 'https://example.test');
    when(
      () => share.share(
        text: any(named: 'text'),
        subject: any(named: 'subject'),
      ),
    ).thenAnswer((_) async => const Right(unit));
  });

  test('a share sheet that cannot open is the failure', () async {
    const failure = UnknownFailure(source: 'sheet');
    when(
      () => share.share(
        text: any(named: 'text'),
        subject: any(named: 'subject'),
      ),
    ).thenAnswer((_) async => const Left(failure));

    final result = await useCase(params(isGuest: true));

    expect(result, const Left<Failure, ShareOutcome>(failure));
  });

  test(
    'a guest shares the public link and the endpoint is not called',
    () async {
      final result = await useCase(params(isGuest: true));

      expect(result.isRight(), isTrue);
      verifyNever(() => repository.getSharePayload(any()));
      verify(
        () => share.share(
          text: 'Chess in the park\nhttps://example.test/kk/e/e-1',
          subject: 'Chess in the park',
        ),
      ).called(1);
    },
  );

  test('a user shares the text of the server payload', () async {
    when(() => repository.getSharePayload('e-1')).thenAnswer(
      (_) async => const Right(
        SharePayload(
          hasLink: true,
          url: 'https://example.test/i/t',
          subject: 'Chess in the park',
          text: 'Chess, Sat 10:00\nhttps://example.test/i/t',
          canManageLink: false,
        ),
      ),
    );

    final result = await useCase(params(isGuest: false));

    expect(
      result.getOrElse(() => const ShareNeedsLink(canManageLink: false)),
      isA<ShareOpened>(),
    );
    verify(
      () => share.share(
        text: 'Chess, Sat 10:00\nhttps://example.test/i/t',
        subject: 'Chess in the park',
      ),
    ).called(1);
  });

  test('a Private Event without a link opens no sheet', () async {
    when(() => repository.getSharePayload('e-1')).thenAnswer(
      (_) async => const Right(
        SharePayload(
          hasLink: false,
          subject: 'Chess in the park',
          text: '',
          canManageLink: true,
        ),
      ),
    );

    final result = await useCase(params(isGuest: false));

    final outcome = result.getOrElse(() => const ShareOpened());
    expect(outcome, isA<ShareNeedsLink>());
    expect((outcome as ShareNeedsLink).canManageLink, isTrue);
    verifyNever(
      () => share.share(
        text: any(named: 'text'),
        subject: any(named: 'subject'),
      ),
    );
  });

  test('a refusal is returned and nothing is shared', () async {
    const failure = UnknownFailure(source: 'test');
    when(() => repository.getSharePayload('e-1'))
        .thenAnswer((_) async => const Left(failure));

    final result = await useCase(params(isGuest: false));

    expect(result, const Left<Failure, ShareOutcome>(failure));
    verifyNever(
      () => share.share(
        text: any(named: 'text'),
        subject: any(named: 'subject'),
      ),
    );
  });
}
