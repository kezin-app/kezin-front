import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_version_actions/legal_version_create_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/blocs/legal_versions/legal_versions_bloc.dart';
import 'package:admin_compliance/src/features/legal_documents/presentation/widgets/legal_versions_view.dart';
import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The legal documents (BRQ-14 S2, 4.6, 4.7), at
/// `/home/compliance/legal-documents`: every version of every document with
/// its state and effective date; super admin and admin create drafts.
@RoutePage()
class AdminLegalDocumentsScreen extends StatelessWidget
    implements AutoRouteWrapper {
  const AdminLegalDocumentsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            sl<LegalVersionsBloc>()..add(const LegalVersionsStartedEvent()),
      ),
      BlocProvider(create: (context) => sl<LegalVersionCreateBloc>()),
    ],
    child: this,
  );

  @override
  Widget build(BuildContext context) => const LegalVersionsView();
}
