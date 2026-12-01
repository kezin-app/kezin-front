import 'package:admin_compliance/src/common/presentation/blocs/submit/submit_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/publish_legal_version_use_case.dart';
import 'package:injectable/injectable.dart';

/// Publishes the first version of a document type at once (D-25). The
/// parameter is the version id.
@injectable
class LegalPublishBloc extends SubmitBloc<String, LegalDocument> {
  LegalPublishBloc(PublishLegalVersionUseCase super.useCase);
}
