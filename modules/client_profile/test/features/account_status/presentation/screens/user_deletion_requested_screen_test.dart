import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/user_deletion_requested_screen.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows pending copy for a deletion request', (tester) async {
    await tester.pumpWidget(const _TestApp(isDeleted: false));

    expect(find.text('Запрошено удаление'), findsOneWidget);
    expect(
      find.textContaining('Запрос на удаление аккаунта обрабатывается'),
      findsOneWidget,
    );
    expect(find.text('Ваш аккаунт удалён'), findsNothing);
    expect(find.text('Выйти'), findsOneWidget);
  });

  testWidgets('shows completed copy for a deleted account', (tester) async {
    await tester.pumpWidget(const _TestApp(isDeleted: true));

    expect(find.text('Ваш аккаунт удалён'), findsOneWidget);
    expect(
      find.textContaining('Этот аккаунт был окончательно удалён'),
      findsOneWidget,
    );
    expect(find.text('Запрошено удаление'), findsNothing);
    expect(find.text('Выйти'), findsOneWidget);
  });
}

class _TestApp extends StatelessWidget {
  const _TestApp({required this.isDeleted});

  final bool isDeleted;

  @override
  Widget build(BuildContext context) => MaterialApp(
    locale: const Locale('ru'),
    theme: DesignTheme.light(),
    localizationsDelegates: const [
      ...GlobalMaterialLocalizations.delegates,
      ClientProfileLocalizations.delegate,
    ],
    supportedLocales: ClientProfileLocalizations.supportedLocales,
    home: UserDeletionRequestedScreen(isDeleted: isDeleted),
  );
}
