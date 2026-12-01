import 'package:admin_compliance/src/common/presentation/blocs/submit/submit_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/create_legal_version_use_case.dart';
import 'package:injectable/injectable.dart';

/// Creates a draft version (BRQ-14 4.6): the new draft is the result.
@injectable
class LegalVersionCreateBloc
    extends SubmitBloc<LegalVersionDraft, LegalDocument> {
  LegalVersionCreateBloc(CreateLegalVersionUseCase super.useCase);
}
