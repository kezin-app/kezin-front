import 'package:client_attendance/src/common/domain/entities/pending_scan.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pending_scan_model.g.dart';

/// The stored form of a [PendingScan].
@JsonSerializable()
class PendingScanModel {
  const PendingScanModel({
    required this.id,
    required this.eventId,
    required this.token,
    required this.joinAndCheckIn,
    required this.scannedAt,
  });

  factory PendingScanModel.fromEntity(PendingScan scan) => PendingScanModel(
    id: scan.id,
    eventId: scan.eventId,
    token: scan.token,
    joinAndCheckIn: scan.joinAndCheckIn,
    scannedAt: scan.scannedAt,
  );

  factory PendingScanModel.fromJson(Map<String, dynamic> json) =>
      _$PendingScanModelFromJson(json);

  final String id;
  final String eventId;
  final String token;
  final bool joinAndCheckIn;
  final DateTime scannedAt;

  Map<String, dynamic> toJson() => _$PendingScanModelToJson(this);

  PendingScan toEntity() => PendingScan(
    id: id,
    eventId: eventId,
    token: token,
    joinAndCheckIn: joinAndCheckIn,
    scannedAt: scannedAt,
  );
}
