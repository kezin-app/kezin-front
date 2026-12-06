import 'package:client_app/src/common/presentation/navigation/request_actions.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

Future<Either<Failure, Unit>> _noCancel(String eventId) async =>
    const Right(unit);

Future<RequestActionHandler> _handler(
  WidgetTester tester,
  Future<Either<Failure, Unit>> Function(String) download,
) async {
  final registry = buildRequestActionRegistry(
    downloadExport: download,
    cancelJoinRequest: _noCancel,
  );
  final handler = registry.handlerFor(RequestActionKind.downloadExport);
  return handler ?? (throw StateError('No handler registered'));
}

const _expired = BackendFailure(
  source: 't',
  message: 'x',
  details: FailureDetails(statusCode: 410, errorCode: 'DATA_EXPORT_EXPIRED'),
);

void main() {
  testWidgets('the download and the join request cancel are registered', (
    tester,
  ) async {
    final registry = buildRequestActionRegistry(
      downloadExport: (_) async => const Right(unit),
      cancelJoinRequest: _noCancel,
    );

    expect(registry.handlerFor(RequestActionKind.downloadExport), isNotNull);
    expect(registry.handlerFor(RequestActionKind.cancelJoinRequest), isNotNull);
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
      (_) async => const Left(NoConnectionFailure(source: 't')),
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

  group('Cancel request (Story 104.3)', () {
    Future<(RequestActionHandler, BuildContext)> cancelHandler(
      WidgetTester tester,
      Future<Either<Failure, Unit>> Function(String) cancel,
    ) async {
      final registry = buildRequestActionRegistry(
        downloadExport: (_) async => const Right(unit),
        cancelJoinRequest: cancel,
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
      final handler = registry.handlerFor(RequestActionKind.cancelJoinRequest);
      return (handler ?? (throw StateError('No handler registered')), context);
    }

    BackendFailure refused(String code) => BackendFailure(
      source: 't',
      message: 'x',
      details: FailureDetails(statusCode: 409, errorCode: code),
    );

    testWidgets('cancels the request of the event and reloads the request', (
      tester,
    ) async {
      final asked = <String>[];
      final (handler, context) = await cancelHandler(tester, (id) async {
        asked.add(id);
        return const Right(unit);
      });

      final changed = await handler.run(
        context,
        const RequestActionRefs(eventId: 'ev-1', participationId: 'p-1'),
      );

      expect(asked, ['ev-1']);
      expect(changed, isTrue);
    });

    testWidgets('a request that is no longer pending reloads, not an error', (
      tester,
    ) async {
      for (final code in [
        'JOIN_REQUEST_NOT_PENDING',
        'JOIN_REQUEST_NOT_FOUND',
      ]) {
        final (handler, context) = await cancelHandler(
          tester,
          (_) async => Left(refused(code)),
        );

        final changed = await handler.run(
          context,
          const RequestActionRefs(eventId: 'ev-1'),
        );

        expect(changed, isTrue, reason: code);
      }
    });

    testWidgets('any other failure is reported', (tester) async {
      final (handler, context) = await cancelHandler(
        tester,
        (_) async => const Left(NoConnectionFailure(source: 't')),
      );

      expect(
        handler.run(context, const RequestActionRefs(eventId: 'ev-1')),
        throwsException,
      );
    });

    testWidgets('without an event id nothing is asked', (tester) async {
      var asked = 0;
      final (handler, context) = await cancelHandler(tester, (_) async {
        asked++;
        return const Right(unit);
      });

      final changed = await handler.run(context, const RequestActionRefs());

      expect(changed, isFalse);
      expect(asked, 0);
    });
  });

  group('report actions open paths', () {
    Future<BuildContext> pumpContext(WidgetTester tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      );
      return context;
    }

    testWidgets('they are registered only with their callbacks', (
      tester,
    ) async {
      final registry = buildRequestActionRegistry(
        downloadExport: (_) async => const Right(unit),
        cancelJoinRequest: _noCancel,
        openCase: (_) {},
        openAppeal: (_) async => false,
      );

      expect(registry.handlerFor(RequestActionKind.openReply), isNotNull);
      expect(registry.handlerFor(RequestActionKind.appeal), isNotNull);
    });

    testWidgets('Open reply passes the case id', (tester) async {
      final opened = <String>[];
      final handler = buildRequestActionRegistry(
        downloadExport: (_) async => const Right(unit),
        cancelJoinRequest: _noCancel,
        openCase: opened.add,
      ).handlerFor(RequestActionKind.openReply);
      final context = await pumpContext(tester);

      final changed = await handler?.run(
        context,
        const RequestActionRefs(caseId: 'case-1'),
      );

      expect(opened, ['case-1']);
      expect(changed, isFalse);
    });

    testWidgets('Appeal of a case opens the appeal path of the reply', (
      tester,
    ) async {
      final paths = <String>[];
      final handler = buildRequestActionRegistry(
        downloadExport: (_) async => const Right(unit),
        cancelJoinRequest: _noCancel,
        openAppeal: (path) async {
          paths.add(path);
          return true;
        },
      ).handlerFor(RequestActionKind.appeal);
      final context = await pumpContext(tester);

      final changed = await handler?.run(
        context,
        const RequestActionRefs(caseId: 'case-1'),
      );

      expect(paths, [
        ClientSafetyPaths.appealOf(
          'case-1',
          subject: AppealSubject.caseReply.name,
        ),
      ]);
      expect(changed, isTrue);
    });

    testWidgets('Appeal of a decision opens the appeal path of it', (
      tester,
    ) async {
      final paths = <String>[];
      final handler = buildRequestActionRegistry(
        downloadExport: (_) async => const Right(unit),
        cancelJoinRequest: _noCancel,
        openAppeal: (path) async {
          paths.add(path);
          return false;
        },
      ).handlerFor(RequestActionKind.appeal);
      final context = await pumpContext(tester);

      final changed = await handler?.run(
        context,
        const RequestActionRefs(decisionId: 'dec-1'),
      );

      expect(paths, [ClientSafetyPaths.appealOf('dec-1')]);
      expect(changed, isFalse);
    });

    testWidgets('Appeal without a case or a decision opens nothing', (
      tester,
    ) async {
      final paths = <String>[];
      final handler = buildRequestActionRegistry(
        downloadExport: (_) async => const Right(unit),
        cancelJoinRequest: _noCancel,
        openAppeal: (path) async {
          paths.add(path);
          return true;
        },
      ).handlerFor(RequestActionKind.appeal);
      final context = await pumpContext(tester);

      final changed = await handler?.run(context, const RequestActionRefs());

      expect(paths, isEmpty);
      expect(changed, isFalse);
    });
  });
}
