import 'package:flutter/widgets.dart';

/// What a request offers to do in its current state (BRQ-02 S8 step 4;
/// `RequestAction.kind` of the contract).
enum RequestActionKind {
  /// Cancel a join request (Epic 104 registers it).
  cancelJoinRequest,

  /// Download a ready data export (Story 102.10).
  downloadExport,

  /// Open the reasoned reply to a report (Epic 111).
  openReply,

  /// Appeal a decision within the appeal window (Epic 111).
  appeal,
}

/// The ids in the owning modules a request action needs (`RequestRefs`).
class RequestActionRefs {
  const RequestActionRefs({
    this.eventId,
    this.participationId,
    this.exportId,
    this.caseId,
    this.decisionId,
  });

  final String? eventId;
  final String? participationId;
  final String? exportId;
  final String? caseId;
  final String? decisionId;
}

/// What the app does for one [RequestActionKind] (BRQ-02 S8 step 4). The
/// module of the request type registers its handler; My requests only draws
/// the actions the server allows and runs the handler.
class RequestActionHandler {
  const RequestActionHandler({required this.label, required this.run});

  /// The localized button text, for example "Download".
  final String Function(BuildContext context) label;

  /// Runs the action; a thrown error is reported to the user. Returns true
  /// when the request changed, so the screen reloads it.
  final Future<bool> Function(BuildContext context, RequestActionRefs refs) run;
}

/// Maps each [RequestActionKind] to its [RequestActionHandler]. Epics 104
/// and 111 register theirs; the client app owns the registry and provides it
/// with a `RepositoryProvider`. An action without a handler is not shown.
class RequestActionRegistry {
  final Map<RequestActionKind, RequestActionHandler> _handlers = {};

  /// Registers [handler] for [kind]; a later registration replaces it.
  void register(RequestActionKind kind, RequestActionHandler handler) =>
      _handlers[kind] = handler;

  /// The handler of [kind], or null when none is registered.
  RequestActionHandler? handlerFor(RequestActionKind kind) => _handlers[kind];
}
