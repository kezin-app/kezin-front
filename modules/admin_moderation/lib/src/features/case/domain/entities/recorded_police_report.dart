import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/police_report.dart';
import 'package:equatable/equatable.dart';

/// What recording a police report left behind: the record the server wrote
/// and the case as the server has it now (null when the reload failed, so
/// the screen reloads it).
final class RecordedPoliceReport extends Equatable {
  const RecordedPoliceReport({required this.report, this.detail});

  final PoliceReport report;
  final CaseDetail? detail;

  @override
  List<Object?> get props => [report, detail];
}
