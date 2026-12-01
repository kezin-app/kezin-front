import 'package:admin_compliance/src/common/presentation/blocs/submit/submit_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/update_legal_text_use_case.dart';
import 'package:injectable/injectable.dart';

/// Saves the text of a draft in one language (BRQ-14 S2 step 2).
@injectable
class LegalTextSaveBloc extends SubmitBloc<LegalTextEdit, LegalDocument> {
  LegalTextSaveBloc(UpdateLegalTextUseCase super.useCase);
}
