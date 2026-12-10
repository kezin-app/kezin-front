// UI matrix of the request detail (BRQ-02 S8 steps 4 and 5, A18, R13, AC15;
// spec-102-10): every request kind and state with exactly the actions it
// allows, the deadline text, the reply and the reason, on the real screen,
// bloc, use cases and repository; only the remote data source is a fake.
import 'dart:async';

import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/data_export/data/api/exports.dart';
import 'package:client_profile/src/features/my_requests/presentation/helpers/request_labels.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

const _guest = ClientViewer.guest;
const _member = ClientViewer.signedIn();
const _unverifiedPhone = ClientViewer.signedIn(phoneVerified: false);
const _suspended = ClientViewer.suspended(reason: 'Spam');
const _banned = ClientViewer.banned(reason: 'Fraud');
final _deletionPending = ClientViewer.deletionPending(
  dueOn: DateTime(2027, 1, 12),
);
const _deleted = ClientViewer.deleted();

/// A restricted session keeps My requests (a suspended user must be able to
/// follow an appeal); a pending or finished deletion has no session left.
final _withSession = {_member, _unverifiedPhone, _suspended, _banned};
final _allViewers = [
  _guest,
  _member,
  _unverifiedPhone,
  _suspended,
  _banned,
  _deletionPending,
  _deleted,
];

late ClientProfileLocalizations _en;

FakeCallControl get _calls => FakeCallControl.instance;

/// The action buttons of the handlers the tests register: "do (kind)".
String _label(RequestActionKind kind) => 'do ${kind.name}';

const _serverKey = <RequestActionKind, String>{
  RequestActionKind.cancelJoinRequest: 'cancel_join_request',
  RequestActionKind.downloadExport: 'download_export',
  RequestActionKind.openReply: 'open_reply',
  RequestActionKind.appeal: 'appeal',
};

/// One kind of request in one state, with what BRQ-02 S8 and the state rule
/// ("Under review -> Approved / Rejected / Done; Under review -> Cancelled,
/// join requests only") allow on it.
class _Case {
  const _Case(
    this.name, {
    required this.type,
    required this.status,
    required this.detail,
    this.actions = const {},
    this.deadline = false,
    this.reason,
    this.reply,
  });

  final String name;
  final String type;
  final String status;
  final String detail;

  /// The actions the server offers in this state, and the screen shows.
  final Set<RequestActionKind> actions;

  /// The server sends a deadline (only an open request shows it).
  final bool deadline;
  final String? reason;
  final String? reply;

  bool get showsDeadline => deadline && status == 'under_review';
}

const _cases = <_Case>[
  _Case(
    'join request, waiting for the organizer',
    type: 'join_request',
    status: 'under_review',
    detail: 'pending',
    actions: {RequestActionKind.cancelJoinRequest},
  ),
  _Case(
    'join request, approved',
    type: 'join_request',
    status: 'approved',
    detail: 'approved',
  ),
  _Case(
    'join request, approved onto the waitlist',
    type: 'join_request',
    status: 'approved',
    detail: 'approved_waitlisted',
  ),
  _Case(
    'join request, declined with a reason',
    type: 'join_request',
    status: 'rejected',
    detail: 'declined',
    reason: 'The group is full',
  ),
  _Case(
    'join request, cancelled by the user',
    type: 'join_request',
    status: 'cancelled',
    detail: 'cancelled',
  ),
  _Case(
    'join request, expired',
    type: 'join_request',
    status: 'cancelled',
    detail: 'expired',
  ),
  _Case(
    'appeal, under review with a deadline',
    type: 'appeal',
    status: 'under_review',
    detail: 'under_review',
    deadline: true,
  ),
  _Case(
    'appeal, upheld',
    type: 'appeal',
    status: 'approved',
    detail: 'upheld',
    reason: 'The restriction was lifted',
  ),
  _Case(
    'appeal, rejected',
    type: 'appeal',
    status: 'rejected',
    detail: 'rejected',
    reason: 'The decision stays',
  ),
  _Case(
    'data export, preparing',
    type: 'export',
    status: 'under_review',
    detail: 'preparing',
  ),
  _Case(
    'data export, ready',
    type: 'export',
    status: 'done',
    detail: 'ready',
    actions: {RequestActionKind.downloadExport},
  ),
  _Case(
    'data export, expired',
    type: 'export',
    status: 'done',
    detail: 'expired',
  ),
  _Case(
    'report, in review with a deadline',
    type: 'report',
    status: 'under_review',
    detail: 'in_review',
    deadline: true,
  ),
  _Case(
    'report, answered: action taken, reply and appeal window',
    type: 'report',
    status: 'done',
    detail: 'answered',
    reply: 'action_taken',
    actions: {RequestActionKind.openReply, RequestActionKind.appeal},
  ),
  _Case(
    'report, closed: no violation found',
    type: 'report',
    status: 'done',
    detail: 'closed',
    reply: 'no_violation_found',
    actions: {RequestActionKind.openReply},
  ),
  _Case(
    'moderation decision, applied: appeal within the window',
    type: 'moderation_decision',
    status: 'done',
    detail: 'applied',
    actions: {RequestActionKind.appeal},
  ),
  _Case(
    'moderation decision, appealed',
    type: 'moderation_decision',
    status: 'under_review',
    detail: 'appealed',
  ),
  _Case(
    'moderation decision, lifted',
    type: 'moderation_decision',
    status: 'done',
    detail: 'lifted',
  ),
  _Case(
    'a kind and a state a newer server adds',
    type: 'badge_dispute',
    status: 'under_review',
    detail: 'frozen',
  ),
];

FakeRequest _toRequest(_Case c, {String id = 'r-1'}) {
  final now = DateTime.now();
  return FakeRequest(
    id: id,
    type: c.type,
    status: c.status,
    statusDetail: c.detail,
    subjectLabel: 'Board games night',
    createdAt: now.subtract(const Duration(days: 4)),
    deadlineAt: c.deadline ? now.add(const Duration(days: 5)) : null,
    reason: c.reason,
    replyOutcome: c.reply,
    actions: [
      for (final kind in c.actions)
        (
          kind: _serverKey[kind] ?? kind.name,
          availableUntil:
              kind == RequestActionKind.appeal ||
                  kind == RequestActionKind.downloadExport
              ? now.add(const Duration(days: 7))
              : null,
        ),
    ],
    timeline: [
      (
        statusDetail: 'received',
        occurredAt: now.subtract(const Duration(days: 4)),
        note: 'Sent from the app',
      ),
      (
        statusDetail: c.detail,
        occurredAt: now.subtract(const Duration(days: 1)),
        note: null,
      ),
    ],
    exportId: 'export-1',
  );
}

Future<ClientTestRouter> _openDetail(
  WidgetTester tester,
  ClientViewer viewer,
  List<FakeRequest> requests, {
  Locale locale = const Locale('en'),
  String id = 'r-1',
  bool registerHandlers = true,
  List<RequestActionKind>? ran,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  sl<FakeRequestsRemoteDataSource>().seed(requests);
  final shell = await pumpClientRoutes(
    tester,
    routes: clientProfilePublicRoutes,
    path: ClientProfilePaths.myRequests,
    locale: locale,
  );
  if (registerHandlers) _registerAll(shell, ran: ran);
  unawaited(shell.root.pushPath(ClientProfilePaths.requestDetailOf(id)));
  await settleClient(tester);
  return shell;
}

void _registerAll(ClientTestRouter shell, {List<RequestActionKind>? ran}) {
  for (final kind in RequestActionKind.values) {
    shell.requestActions.register(
      kind,
      RequestActionHandler(
        label: (_) => _label(kind),
        run: (context, refs) async {
          ran?.add(kind);
          return false;
        },
      ),
    );
  }
}

Finder _actionButton(RequestActionKind kind) =>
    find.widgetWithText(KezinButton, _label(kind));

void main() {
  setUpAll(() async => _en = await loadProfileL10n(const Locale('en')));

  group('who sees what', () {
    final matrix = <ShownWhen<ClientViewer>>[
      ShownWhen(
        'the status timeline',
        brq: 'BRQ-02 S8 step 4, R13',
        when: _withSession,
        finder: () => find.byType(ListView),
      ),
      ShownWhen(
        'the load-failed state with Retry',
        brq: 'spec-102-10 (error state with Retry; no session: nothing)',
        when: {_guest, _deletionPending, _deleted},
        finder: () => find.byType(KezinAnswerPage),
      ),
    ];
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final viewer in _allViewers) {
        testWidgets('${viewer.label} in ${locale.languageCode}', (
          tester,
        ) async {
          await _openDetail(
            tester,
            viewer,
            [_toRequest(_cases.first)],
            locale: locale,
          );
          expectShownWhen(matrix, viewer);
        });
      }
    }

    testWidgets('a guest sees nothing of the request and no action', (
      tester,
    ) async {
      await _openDetail(tester, _guest, [_toRequest(_cases.first)]);
      expect(find.text('Board games night'), findsNothing);
      expect(_actionButton(RequestActionKind.cancelJoinRequest), findsNothing);
    });
  });

  group('every kind and state shows exactly the actions it allows', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final c in _cases) {
        testWidgets('${c.name} in ${locale.languageCode}', (tester) async {
          await _openDetail(
            tester,
            _member,
            [_toRequest(c)],
            locale: locale,
          );
          final l10n = await loadProfileL10n(locale);
          expect(
            find.text(l10n.requestTypeLabel(c.type)),
            // The generic "Request" is also the title of the page.
            c.type == 'badge_dispute' ? findsWidgets : findsOneWidget,
            reason: 'the type of the request',
          );
          expect(find.text('Board games night'), findsOneWidget);
          expect(
            find.text(l10n.requestStatusLabel(c.detail)),
            findsWidgets,
            reason: 'the state of the request',
          );
          for (final kind in RequestActionKind.values) {
            expect(
              _actionButton(kind),
              c.actions.contains(kind) ? findsOneWidget : findsNothing,
              reason: '${kind.name} on ${c.name} (BRQ-02 S8 step 4)',
            );
          }
          expect(
            find.textContaining(
              l10n.requestDetailDeadline('\u0000').split('\u0000').first,
            ),
            c.showsDeadline ? findsOneWidget : findsNothing,
            reason: "the deadline is the open request's alone",
          );
          expect(
            find.text(l10n.requestDetailReason),
            c.reason == null ? findsNothing : findsOneWidget,
          );
          final reason = c.reason;
          if (reason != null) {
            expect(find.text(reason), findsOneWidget);
          }
          expect(
            find.text(l10n.requestDetailReplyActionTaken),
            c.reply == 'action_taken' ? findsOneWidget : findsNothing,
          );
          expect(
            find.text(l10n.requestDetailReplyNoViolation),
            c.reply == 'no_violation_found' ? findsOneWidget : findsNothing,
          );
        });
      }
    }

    testWidgets('an unknown kind and state read generically (S8 step 5)', (
      tester,
    ) async {
      await _openDetail(tester, _member, [_toRequest(_cases.last)]);
      expect(find.text(_en.requestTypeOther), findsWidgets);
      expect(find.text(_en.requestStatusOther), findsWidgets);
    });

    testWidgets('an action kind the client does not know is not shown', (
      tester,
    ) async {
      final request = _toRequest(_cases.first);
      await _openDetail(tester, _member, [
        FakeRequest(
          id: request.id,
          type: request.type,
          status: request.status,
          statusDetail: request.statusDetail,
          subjectLabel: request.subjectLabel,
          createdAt: request.createdAt,
          actions: [(kind: 'withdraw_everything', availableUntil: null)],
        ),
      ]);
      expect(find.byType(KezinButton), findsNothing);
    });

    testWidgets('an action without a registered handler is not shown', (
      tester,
    ) async {
      await _openDetail(
        tester,
        _member,
        [_toRequest(_cases.first)],
        registerHandlers: false,
      );
      expect(find.byType(KezinButton), findsNothing);
    });

    testWidgets('the availability of an action is shown as a date', (
      tester,
    ) async {
      await _openDetail(tester, _member, [_toRequest(_cases[10])]);
      expect(
        find.textContaining(
          _en.requestDetailActionUntil('\u0000').split('\u0000').first,
        ),
        findsOneWidget,
      );
    });

    testWidgets('a reply the client does not know shows no reply line', (
      tester,
    ) async {
      final c = _cases[13];
      await _openDetail(tester, _member, [
        FakeRequest(
          id: 'r-1',
          type: c.type,
          status: c.status,
          statusDetail: c.detail,
          subjectLabel: 'Board games night',
          createdAt: DateTime.now(),
          replyOutcome: 'something_new',
        ),
      ]);
      expect(find.text(_en.requestDetailReplyActionTaken), findsNothing);
      expect(find.text(_en.requestDetailReplyNoViolation), findsNothing);
    });

    testWidgets('the timeline lists the steps oldest first with notes', (
      tester,
    ) async {
      await _openDetail(tester, _member, [_toRequest(_cases[1])]);
      expect(find.text('Sent from the app'), findsOneWidget);
      final received = tester.getTopLeft(
        find.text(_en.requestStatusReceived),
      );
      final approved = tester.getTopLeft(
        find.text(_en.requestStatusApproved).last,
      );
      expect(received.dy, lessThan(approved.dy));
    });
  });

  group('actions', () {
    testWidgets('a tap runs the handler of its kind with the refs', (
      tester,
    ) async {
      final ran = <RequestActionKind>[];
      await _openDetail(tester, _member, [_toRequest(_cases[13])], ran: ran);
      await tester.tap(_actionButton(RequestActionKind.openReply));
      await settleClient(tester);
      expect(ran, [RequestActionKind.openReply]);
    });

    testWidgets('Download of a ready export opens a fresh link (D6)', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      await tester.runAsync(() => seedDataExport(UserDataExportStatus.ready));
      sl<FakeRequestsRemoteDataSource>().seed([_toRequest(_cases[10])]);
      final shell = await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.myRequests,
      );
      // What the app registers: the use case of the data export feature.
      shell.requestActions.register(
        RequestActionKind.downloadExport,
        RequestActionHandler(
          label: (_) => _label(RequestActionKind.downloadExport),
          run: (context, refs) async {
            final exportId = refs.exportId;
            if (exportId == null) return false;
            final result = await sl<OpenDataExportUseCase>()(exportId);
            return result.isLeft();
          },
        ),
      );
      unawaited(shell.root.pushPath(ClientProfilePaths.requestDetailOf('r-1')));
      await settleClient(tester);
      await tester.tap(_actionButton(RequestActionKind.downloadExport));
      await settleClient(tester);
      expect(sl<FakeDataExportLauncher>().opened, hasLength(1));
      expect(_calls.calls(FakeDataExportRemoteDataSource.downloadOp), 1);
    });

    testWidgets('a handler that changed the request reloads it', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      sl<FakeRequestsRemoteDataSource>().seed([_toRequest(_cases.first)]);
      final shell = await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.myRequests,
      );
      shell.requestActions.register(
        RequestActionKind.cancelJoinRequest,
        RequestActionHandler(
          label: (_) => _label(RequestActionKind.cancelJoinRequest),
          run: (context, refs) async => true,
        ),
      );
      unawaited(shell.root.pushPath(ClientProfilePaths.requestDetailOf('r-1')));
      await settleClient(tester);
      expect(_calls.calls(FakeRequestsRemoteDataSource.detailOp), 1);
      await tester.tap(_actionButton(RequestActionKind.cancelJoinRequest));
      await settleClient(tester);
      expect(_calls.calls(FakeRequestsRemoteDataSource.detailOp), 2);
    });

    testWidgets('a handler that throws: a Snackbar, the request stays', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      sl<FakeRequestsRemoteDataSource>().seed([_toRequest(_cases.first)]);
      final shell = await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.myRequests,
      );
      shell.requestActions.register(
        RequestActionKind.cancelJoinRequest,
        RequestActionHandler(
          label: (_) => _label(RequestActionKind.cancelJoinRequest),
          run: (context, refs) async => throw StateError('no network'),
        ),
      );
      unawaited(shell.root.pushPath(ClientProfilePaths.requestDetailOf('r-1')));
      await settleClient(tester);
      await tester.tap(_actionButton(RequestActionKind.cancelJoinRequest));
      await settleClient(tester);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text(_en.requestDetailActionFailed), findsOneWidget);
      expect(_calls.calls(FakeRequestsRemoteDataSource.detailOp), 1);
    });
  });

  group('states', () {
    testWidgets('a request that no longer exists: a message, then the list', (
      tester,
    ) async {
      final shell = await _openDetail(
        tester,
        _member,
        [_toRequest(_cases.first)],
        id: 'gone',
      );
      expect(find.text(_en.requestDetailNotFound), findsOneWidget);
      expect(shell.pushedPaths.last, ClientProfilePaths.myRequests);
    });

    testWidgets('load fails: the error state with Retry', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      sl<FakeRequestsRemoteDataSource>().seed([_toRequest(_cases.first)]);
      final shell = await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.myRequests,
      );
      _calls.failNext(FakeRequestsRemoteDataSource.detailOp);
      unawaited(shell.root.pushPath(ClientProfilePaths.requestDetailOf('r-1')));
      await settleClient(tester);
      expect(find.text(_en.requestsErrorTitle), findsOneWidget);
      expect(find.text(_en.sessionsRetry), findsOneWidget);
      expect(find.text(_en.requestDetailTimeline), findsNothing);
    });

    testWidgets('offline: the offline state with Retry', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      sl<FakeRequestsRemoteDataSource>().seed([_toRequest(_cases.first)]);
      final shell = await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.myRequests,
      );
      _calls.failNextOffline(FakeRequestsRemoteDataSource.detailOp);
      unawaited(shell.root.pushPath(ClientProfilePaths.requestDetailOf('r-1')));
      await settleClient(tester);
      expect(find.text(_en.requestsOfflineTitle), findsWidgets);
      expect(find.text(_en.requestDetailTimeline), findsNothing);
    });
  });

  group('layout', () {
    testClientLayouts('request detail with long texts', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      final base = _toRequest(_cases[13]);
      sl<FakeRequestsRemoteDataSource>().seed([
        FakeRequest(
          id: 'r-1',
          type: base.type,
          status: base.status,
          statusDetail: base.statusDetail,
          subjectLabel:
              'Очень длинное название события, которое не помещается '
              'в одну строку',
          createdAt: base.createdAt,
          reason:
              'Өте ұзын себеп: шешім ережелерді бірнеше рет бұзғаны '
              'үшін қабылданды',
          replyOutcome: 'action_taken',
          actions: base.actions,
          timeline: base.timeline,
        ),
      ]);
      await layout.pump(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.requestDetailOf('r-1'),
      );
      expect(find.byType(ListView), findsOneWidget);
    });
  });
}
