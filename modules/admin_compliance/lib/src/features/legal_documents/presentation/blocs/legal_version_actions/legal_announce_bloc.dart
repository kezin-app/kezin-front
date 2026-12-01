import 'package:admin_compliance/src/common/presentation/blocs/submit/submit_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:admin_compliance/src/features/legal_documents/domain/usecases/announce_legal_version_use_case.dart';
import 'package:injectable/injectable.dart';

/// Announces a draft with its effective date (BRQ-14 A3).
@injectable
class LegalAnnounceBloc extends SubmitBloc<LegalAnnouncement, LegalDocument> {
  LegalAnnounceBloc(AnnounceLegalVersionUseCase super.useCase);
}
