import 'dart:convert';
import 'dart:io';

import 'package:client_safety/src/features/reports/domain/entities/report_draft.dart';
import 'package:client_safety/src/features/reports/domain/repositories/pending_reports_store.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The queue of reports waiting for a network, on the device's
/// [LocalStorage] under one key (BRQ-11 A4). The screenshots are kept as
/// their file paths and read again when the report is sent; a file that is
/// gone is left out. An unreadable queue reads as empty.
@Singleton(as: PendingReportsStore)
class LocalPendingReportsStore implements PendingReportsStore {
  LocalPendingReportsStore(this._storage);

  static const key = 'pending_reports';

  final LocalStorage _storage;

  @override
  FutureEither<List<ReportDraft>> readAll() async {
    try {
      final raw = await _storage.read(key: key);
      if (raw == null) return const Right([]);
      final list = jsonDecode(raw) as List<dynamic>;
      return Right([
        for (final item in list)
          await _fromJson((item as Map).cast<String, dynamic>()),
      ]);
    } on Object {
      return const Right([]);
    }
  }

  @override
  FutureEither<Unit> add(ReportDraft draft) => _write((items) {
    final json = _toJson(draft);
    return [
      for (final item in items)
        if (item['idempotencyKey'] != draft.idempotencyKey) item,
      json,
    ];
  });

  @override
  FutureEither<Unit> remove(String idempotencyKey) => _write(
    (items) => [
      for (final item in items)
        if (item['idempotencyKey'] != idempotencyKey) item,
    ],
  );

  FutureEither<Unit> _write(
    List<Map<String, dynamic>> Function(List<Map<String, dynamic>>) change,
  ) async {
    try {
      final raw = await _storage.read(key: key);
      final current = raw == null
          ? <Map<String, dynamic>>[]
          : [
              for (final item in jsonDecode(raw) as List<dynamic>)
                (item as Map).cast<String, dynamic>(),
            ];
      final next = change(current);
      if (next.isEmpty) {
        await _storage.delete(key: key);
      } else {
        await _storage.write(key: key, value: jsonEncode(next));
      }
      return const Right(unit);
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType._write'));
    }
  }

  static Map<String, dynamic> _toJson(ReportDraft draft) => {
    'kind': draft.kind.name,
    'targetId': draft.targetId,
    'categoryCode': draft.categoryCode,
    'description': draft.description,
    'idempotencyKey': draft.idempotencyKey,
    'evidence': [
      for (final file in draft.evidence)
        {
          'path': file.sourcePath,
          'name': file.filename,
          'type': file.contentType,
        },
    ],
    'happenedOffline': draft.happenedOffline,
    'offlineDate': draft.offlineDate?.toIso8601String(),
    'contactAllowed': draft.contactAllowed,
    'isDepictedPerson': draft.isDepictedPerson,
  };

  static Future<ReportDraft> _fromJson(Map<String, dynamic> json) async {
    final files = <AppPickedFile>[];
    for (final item in json['evidence'] as List<dynamic>) {
      final map = (item as Map).cast<String, dynamic>();
      final file = File(map['path'] as String);
      if (!file.existsSync()) continue;
      files.add(
        AppPickedFile(
          bytes: await file.readAsBytes(),
          filename: map['name'] as String,
          sourcePath: file.path,
          contentType: map['type'] as String?,
        ),
      );
    }
    final date = json['offlineDate'] as String?;
    return ReportDraft(
      kind: ReportTargetKind.values.byName(json['kind'] as String),
      targetId: json['targetId'] as String?,
      categoryCode: json['categoryCode'] as String,
      description: json['description'] as String,
      idempotencyKey: json['idempotencyKey'] as String,
      evidence: files,
      happenedOffline: json['happenedOffline'] as bool,
      offlineDate: date == null ? null : DateTime.parse(date),
      contactAllowed: json['contactAllowed'] as bool,
      isDepictedPerson: json['isDepictedPerson'] as bool,
    );
  }
}
