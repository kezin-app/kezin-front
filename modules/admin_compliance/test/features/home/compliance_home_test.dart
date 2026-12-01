import 'package:admin_compliance/src/features/home/domain/entities/compliance_entry.dart';
import 'package:admin_compliance/src/features/home/domain/usecases/get_compliance_entries_use_case.dart';
import 'package:admin_compliance/src/features/home/presentation/blocs/compliance_home/compliance_home_bloc.dart';
import 'package:admin_compliance/src/features/home/presentation/widgets/compliance_home_view.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

import '../../helpers/log_fixtures.dart';
import '../../helpers/pump_compliance.dart';

void main() {
  late MockSession session;
  late GetComplianceEntriesUseCase useCase;

  setUp(() {
    session = MockSession();
    useCase = GetComplianceEntriesUseCase(session);
  });

  Future<List<ComplianceEntry>> entriesOf(AdminStaffRole role) async {
    when(() => session.currentStaff).thenReturn(staffOf(role));
    final result = await useCase(const NoParams());
    return result.toOption().toNullable() ?? const [];
  }

  group('GetComplianceEntriesUseCase', () {
    test('the founder and an admin see both logs and the incidents', () async {
      for (final role in [AdminStaffRole.superAdmin, AdminStaffRole.admin]) {
        expect(await entriesOf(role), [
          ComplianceEntry.actionLog,
          ComplianceEntry.accessLog,
          ComplianceEntry.incidents,
          ComplianceEntry.legalDocuments,
          ComplianceEntry.appConfig,
          ComplianceEntry.serverConfig,
        ]);
      }
    });

    test('a moderator sees the action log, not the access log', () async {
      expect(await entriesOf(AdminStaffRole.moderator), [
        ComplianceEntry.actionLog,
        ComplianceEntry.legalDocuments,
        ComplianceEntry.appConfig,
        ComplianceEntry.serverConfig,
      ]);
    });

    test('support sees no log, only what it may read', () async {
      expect(await entriesOf(AdminStaffRole.support), [
        ComplianceEntry.legalDocuments,
        ComplianceEntry.appConfig,
        ComplianceEntry.serverConfig,
      ]);
    });

    test('nobody signed in is unauthorized', () async {
      when(() => session.currentStaff).thenReturn(null);
      final result = await useCase(const NoParams());
      expect(result.isLeft(), isTrue);
    });
  });

  group('ComplianceHomeView', () {
    Future<void> pump(WidgetTester tester, AdminStaffRole role) async {
      when(() => session.currentStaff).thenReturn(staffOf(role));
      final bloc = ComplianceHomeBloc(useCase);
      addTearDown(bloc.close);
      await pumpCompliance(
        tester,
        BlocProvider.value(value: bloc, child: const ComplianceHomeView()),
      );
      bloc.add(const ComplianceHomeStartedEvent());
      await settle(tester);
    }

    testWidgets('an admin sees a card per log and the incidents', (
      tester,
    ) async {
      await pump(tester, AdminStaffRole.admin);
      expect(find.text('Action log'), findsOneWidget);
      expect(find.text('Access log'), findsOneWidget);
      expect(find.text('Security incidents'), findsOneWidget);
    });

    testWidgets('a moderator does not see the access log', (tester) async {
      await pump(tester, AdminStaffRole.moderator);
      expect(find.text('Action log'), findsOneWidget);
      expect(find.text('Access log'), findsNothing);
      expect(find.text('Security incidents'), findsNothing);
    });

    testWidgets('support sees the legal documents only', (tester) async {
      await pump(tester, AdminStaffRole.support);
      expect(find.text('Legal documents'), findsOneWidget);
      expect(find.text('Action log'), findsNothing);
      expect(find.text('Access log'), findsNothing);
    });
  });
}
