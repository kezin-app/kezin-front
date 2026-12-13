import 'package:admin_api/admin_api.dart';
import 'package:admin_moderation/src/common/domain/entities/report_case_kind.dart';
import 'package:admin_moderation/src/features/case/data/datasources/reply_remote_data_source.dart';
import 'package:admin_moderation/src/features/case/data/mappers/case_mapper.dart';
import 'package:admin_moderation/src/features/case/data/mappers/reply_mapper.dart';
import 'package:admin_moderation/src/features/case/domain/entities/case_detail.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_request.dart';
import 'package:admin_moderation/src/features/case/domain/entities/reply_template.dart';
import 'package:admin_moderation/src/features/case/domain/repositories/reply_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ReplyRepository)
class ReplyRepositoryImpl implements ReplyRepository {
  ReplyRepositoryImpl(this._remoteDataSource);

  final ReplyRemoteDataSource _remoteDataSource;

  @override
  FutureEither<List<ReplyTemplate>> listTemplates({
    ReplyTemplatePurpose purpose = ReplyTemplatePurpose.reporterReply,
    ReportCaseKind? caseKind,
  }) async {
    final source = '$runtimeType.listTemplates';
    try {
      final response = await _remoteDataSource.listTemplates(
        switch (purpose) {
          ReplyTemplatePurpose.reporterReply =>
            AdminReportTemplatePurpose.reporterReply,
          ReplyTemplatePurpose.appealReply =>
            AdminReportTemplatePurpose.appealReply,
          ReplyTemplatePurpose.invitationFileReply =>
            AdminReportTemplatePurpose.invitationFileReply,
        },
        caseKind: switch (caseKind) {
          null => null,
          ReportCaseKind.report => AdminReportCaseKind.report,
          ReportCaseKind.guestComplaint => AdminReportCaseKind.guestComplaint,
          ReportCaseKind.appeal => AdminReportCaseKind.appeal,
          ReportCaseKind.eventReview => AdminReportCaseKind.eventReview,
          ReportCaseKind.staffReport => AdminReportCaseKind.staffReport,
        },
      );
      return Right([for (final item in response.items) item.toEntity()]);
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }

  @override
  FutureEither<CaseDetail> replyToCase(ReplyRequest request) async {
    final source = '$runtimeType.replyToCase';
    try {
      final response = await _remoteDataSource.replyToCase(
        caseId: request.caseId,
        body: request.toApi(),
      );
      return Right(response.toEntity());
    } on Object catch (error) {
      return Left(error.toAdminApiFailure(source: source));
    }
  }
}
