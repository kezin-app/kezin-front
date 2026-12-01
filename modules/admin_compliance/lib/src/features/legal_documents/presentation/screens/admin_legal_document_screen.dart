import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version/legal_version_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version_actions/legal_announce_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version_actions/legal_publish_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version_actions/legal_text_save_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/widgets/legal_document_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// One version of a legal document with its texts in KK, RU and EN (BRQ-14
/// S2), at `/home/compliance/legal-documents/:versionId`: a draft is edited,
/// announced or published; any other version is read.
@RoutePage()
class AdminLegalDocumentScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const AdminLegalDocumentScreen({
    @PathParam('versionId') required this.versionId,
    super.key,
  });

  final String versionId;

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            sl<LegalVersionBloc>()..add(LegalVersionStartedEvent(versionId)),
      ),
      BlocProvider(create: (context) => sl<LegalTextSaveBloc>()),
      BlocProvider(create: (context) => sl<LegalAnnounceBloc>()),
      BlocProvider(create: (context) => sl<LegalPublishBloc>()),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => const LegalDocumentView();
}
