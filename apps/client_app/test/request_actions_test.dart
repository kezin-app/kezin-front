import 'package:client_app/src/common/presentation/navigation/request_actions.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

Future<RequestActionHandler> _handler(
  WidgetTester tester,
  Future<Either<Failure, Unit>> Function(String) download,
) async {
  final registry = buildRequestActionRegistry(downloadExport: download);
  final handler = registry.handlerFor(RequestActionKind.downloadExport);
  return handler ?? (throw StateError('No handler registered'));
}

const _expired = BackendFailure(
  source: 't',
  message: 'x',
  details: FailureDetails(statusCode: 410, errorCode: 'DATA_EXPORT_EXPIRED'),
);

void main() {
  testWidgets('only the export download is registered by this story', (
    tester,
  ) async {
    final registry = buildRequestActionRegistry(
      downloadExport: (_) async => const Right(unit),
    );

    expect(registry.handlerFor(RequestActionKind.downloadExport), isNotNull);
    expect(registry.handlerFor(RequestActionKind.cancelJoinRequest), isNull);
    expect(registry.handlerFor(RequestActionKind.appeal), isNull);
    expect(registry.handlerFor(RequestActionKind.openReply), isNull);
  });

  testWidgets('Download opens the link of the export of the request', (
    tester,
  ) async {
    final asked = <String>[];
    final handler = await _handler(tester, (id) async {
      asked.add(id);
      return const Right(unit);
    });

    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    final changed = await handler.run(
      context,
      const RequestActionRefs(exportId: 'e-1'),
    );

    expect(asked, ['e-1']);
    expect(changed, isFalse);
  });

  testWidgets('an expired export asks the screen to read the request again', (
    tester,
  ) async {
    final handler = await _handler(tester, (_) async => const Left(_expired));
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );

    final changed = await handler.run(
      context,
      const RequestActionRefs(exportId: 'e-1'),
    );

    expect(changed, isTrue);
  });

  testWidgets('another failure is thrown for the screen to report', (
    tester,
  ) async {
    final handler = await _handler(
      tester,
      (_) async => Left(NoConnectionFailure(source: 't')),
    );
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );

    expect(
      handler.run(context, const RequestActionRefs(exportId: 'e-1')),
      throwsException,
    );
  });

  testWidgets('without an export id nothing is asked', (tester) async {
    var asked = 0;
    final handler = await _handler(tester, (_) async {
      asked++;
      return const Right(unit);
    });
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );

    final changed = await handler.run(context, const RequestActionRefs());

    expect(changed, isFalse);
    expect(asked, 0);
  });
}
