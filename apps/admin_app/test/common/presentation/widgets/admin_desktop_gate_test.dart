import 'package:admin_app/app/app.dart';
import 'package:admin_app/gen/l10n/admin_app_localizations.dart';
import 'package:admin_app/src/common/presentation/widgets/admin_desktop_gate.dart';
import 'package:admin_app/src/common/presentation/widgets/admin_desktop_gate_page.dart';
import 'package:admin_auth/admin_auth.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';

const _gateLabel = 'Kezin Admin is available only in a desktop browser';
const _narrow = Size(1023, 800);
const _desktop = Size(1024, 800);

void _setWindow(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
}

void main() {
  usePackageAssets();

  group('AdminDesktopGate', () {
    late int contentInits;

    Widget host() => MaterialApp(
      theme: KezinTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
        SharedLocalizations.delegate,
        AdminAppLocalizations.delegate,
      ],
      supportedLocales: AdminAppLocalizations.supportedLocales,
      builder: (context, child) =>
          AdminDesktopGate(child: child ?? const SizedBox.shrink()),
      home: _Content(onInit: () => contentInits++),
    );

    setUp(() => contentInits = 0);

    testWidgets('below 1024 shows the gate and does not build the content', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      _setWindow(tester, _narrow);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      expect(find.byType(AdminDesktopGatePage), findsOneWidget);
      expect(find.text('Use a desktop browser'), findsOneWidget);
      expect(find.bySemanticsLabel(_gateLabel), findsOneWidget);
      expect(find.byType(_Content), findsNothing);
      expect(contentInits, 0);
      semantics.dispose();
    });

    testWidgets('at 1024 shows the content', (tester) async {
      _setWindow(tester, _desktop);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(host());
      await tester.pumpAndSettle();

      expect(find.byType(AdminDesktopGatePage), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
      expect(contentInits, 1);
    });

    testWidgets('narrow first, then wide builds the content once', (
      tester,
    ) async {
      _setWindow(tester, _narrow);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
      expect(contentInits, 0);

      _setWindow(tester, _desktop);
      await tester.pumpAndSettle();

      expect(find.byType(AdminDesktopGatePage), findsNothing);
      expect(contentInits, 1);
    });

    testWidgets('narrowing hides the content alive; widening restores it', (
      tester,
    ) async {
      _setWindow(tester, _desktop);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(host());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'unsaved draft');

      _setWindow(tester, _narrow);
      await tester.pumpAndSettle();

      expect(find.byType(AdminDesktopGatePage), findsOneWidget);
      final hidden = find.byType(_Content, skipOffstage: false);
      expect(hidden, findsOneWidget);
      expect(find.byType(_Content), findsNothing);
      expect(
        TickerMode.valuesOf(tester.element(hidden)).enabled,
        isFalse,
      );

      _setWindow(tester, _desktop);
      await tester.pumpAndSettle();

      expect(find.byType(AdminDesktopGatePage), findsNothing);
      expect(find.text('unsaved draft'), findsOneWidget);
      expect(
        TickerMode.valuesOf(tester.element(find.byType(_Content))).enabled,
        isTrue,
      );
      expect(contentInits, 1);
    });
  });

  group('App behind the desktop gate', () {
    late _MockSessionBloc sessionBloc;

    setUpAll(() {
      registerFallbackValue(const SessionEvent.checkRequested());
      registerFallbackValue(Future<void>.value);
    });

    setUp(() async {
      await sl.reset();
      sessionBloc = _MockSessionBloc();
      when(() => sessionBloc.state).thenReturn(const SessionState());
      when(
        () => sessionBloc.stream,
      ).thenAnswer((_) => const Stream<SessionState>.empty());
      when(sessionBloc.close).thenAnswer((_) async {});
      final apiClientFactory = _MockApiClientFactory();
      when(
        () => apiClientFactory.registerUnauthorizedHandler(any()),
      ).thenReturn(null);
      when(
        () => apiClientFactory.unregisterUnauthorizedHandler(any()),
      ).thenReturn(null);
      sl
        ..registerSingleton<ApiClientFactory>(apiClientFactory)
        ..registerFactory<SessionBloc>(() => sessionBloc)
        ..registerSingleton<Talker>(Talker());
    });

    tearDown(sl.reset);

    testWidgets('below 1024: the gate, and no session request', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      _setWindow(tester, _narrow);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const App());
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.bySemanticsLabel(_gateLabel), findsOneWidget);
      verifyNever(() => sessionBloc.add(any()));
      semantics.dispose();
    });

    testWidgets('at 1024: the content, and one session check', (tester) async {
      _setWindow(tester, _desktop);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const App());
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(AdminDesktopGatePage), findsNothing);
      verify(
        () => sessionBloc.add(const SessionEvent.checkRequested()),
      ).called(1);

      // Narrowing and widening again sends no new check.
      clearInteractions(sessionBloc);
      _setWindow(tester, _narrow);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(AdminDesktopGatePage), findsOneWidget);
      _setWindow(tester, _desktop);
      await tester.pump(const Duration(milliseconds: 100));
      verifyNever(() => sessionBloc.add(any()));
    });
  });
}

class _Content extends StatefulWidget {
  const _Content({required this.onInit});

  final VoidCallback onInit;

  @override
  State<_Content> createState() => _ContentState();
}

class _ContentState extends State<_Content> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: TextField()));
}

class _MockSessionBloc extends Mock implements SessionBloc {}

class _MockApiClientFactory extends Mock implements ApiClientFactory {}
