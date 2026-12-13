import 'package:client_events/src/common/event_view/domain/entities/event_image.dart';
import 'package:client_events/src/common/event_view/domain/entities/event_organizer_info.dart';
import 'package:client_events/src/features/event_editor/data/api/event_author/kezin_event_author_api.dart';
import 'package:client_events/src/features/event_editor/data/datasources/event_author_remote_data_source.dart';
import 'package:client_events/src/features/event_editor/data/repositories/event_author_repository_impl.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements EventAuthorRemoteDataSource {}

EventAuthorProfile _profile({
  bool? isCommercial = true,
  Map<String, Object?>? avatar,
  Map<String, Object?>? reputation,
}) => EventAuthorProfile.fromJson({
  'display_name': 'Aigerim',
  'is_commercial': ?isCommercial,
  'avatar': ?avatar,
  'stats': {
    'events_created': 4,
    'events_attended': 9,
    'reputation': ?reputation,
  },
});

void main() {
  late _MockRemote remote;
  late EventAuthorRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    repository = EventAuthorRepositoryImpl(remote);
  });

  test('maps the public profile to the Organizer row', () async {
    when(() => remote.getProfile('u-1')).thenAnswer(
      (_) async => _profile(
        avatar: {'url': 'https://x/a.jpg', 'alt_text': 'Aigerim'},
        reputation: {'attendance_rate_percent': 95},
      ),
    );

    final result = await repository.read('u-1');

    expect(
      result.getOrElse(() => throw StateError('failed')),
      const EventOrganizerInfo(
        userId: 'u-1',
        name: 'Aigerim',
        avatar: EventImage(url: 'https://x/a.jpg', altText: 'Aigerim'),
        isCommercial: true,
        eventsCreated: 4,
        eventsAttended: 9,
        attendanceRatePercent: 95,
      ),
    );
  });

  test(
    'a profile without an avatar, a flag or a rate has none of them',
    () async {
      when(
        () => remote.getProfile('u-1'),
      ).thenAnswer((_) async => _profile(isCommercial: null));

      final info = (await repository.read(
        'u-1',
      )).getOrElse(() => throw StateError('failed'));

      expect(info.avatar, isNull);
      expect(info.isCommercial, isFalse);
      expect(info.attendanceRatePercent, isNull);
    },
  );

  test('a transport error is a failure, not a throw', () async {
    when(() => remote.getProfile('u-1')).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/v1/users/u-1'),
        type: DioExceptionType.connectionError,
      ),
    );

    final result = await repository.read('u-1');

    expect(result.isLeft(), isTrue);
    expect(
      result.swap().getOrElse(() => throw StateError('ok')),
      isA<Failure>(),
    );
  });

  test('any other exception is a failure, not a throw', () async {
    when(() => remote.getProfile('u-1')).thenThrow(Exception('offline'));

    expect((await repository.read('u-1')).isLeft(), isTrue);
  });

  test('an error that is not an exception is an invalid response', () async {
    when(() => remote.getProfile('u-1')).thenThrow(StateError('bad json'));

    final result = await repository.read('u-1');

    expect(
      result.swap().getOrElse(() => throw StateError('ok')),
      isA<InvalidResponseFailure>(),
    );
  });
}
