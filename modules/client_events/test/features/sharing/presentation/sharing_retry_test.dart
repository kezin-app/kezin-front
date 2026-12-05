import 'dart:async';

import 'package:client_events/gen/l10n/client_events_localizations.dart';
import 'package:client_events/src/common/invitations/domain/entities/private_link.dart';
import 'package:client_events/src/common/invitations/domain/entities/private_link_preview.dart';
import 'package:client_events/src/features/sharing/domain/usecases/create_private_link_use_case.dart';
import 'package:client_events/src/features/sharing/domain/usecases/get_private_link_use_case.dart';
import 'package:client_events/src/features/sharing/domain/usecases/preview_private_link_use_case.dart';
import 'package:client_events/src/features/sharing/domain/usecases/private_link_params.dart';
import 'package:client_events/src/features/sharing/domain/usecases/private_link_token_params.dart';
import 'package:client_events/src/features/sharing/domain/usecases/redeem_private_link_use_case.dart';
import 'package:client_events/src/features/sharing/domain/usecases/regenerate_private_link_use_case.dart';
import 'package:client_events/src/features/sharing/domain/usecases/revoke_private_link_use_case.dart';
import 'package:client_events/src/features/sharing/domain/usecases/update_private_link_use_case.dart';
import 'package:client_events/src/features/sharing/presentation/blocs/private_invite/private_invite_bloc.dart';
import 'package:client_events/src/features/sharing/presentation/blocs/private_link/private_link_bloc.dart';
import 'package:client_events/src/features/sharing/presentation/widgets/private_invite_view.dart';
import 'package:client_events/src/features/sharing/presentation/widgets/private_link_view.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';

class _MockPreview extends Mock implements PreviewPrivateLinkUseCase {}

class _MockRedeem extends Mock implements RedeemPrivateLinkUseCase {}

class _MockGet extends Mock implements GetPrivateLinkUseCase {}

class _MockCreate extends Mock implements CreatePrivateLinkUseCase {}

class _MockUpdate extends Mock implements UpdatePrivateLinkUseCase {}

class _MockRegenerate extends Mock implements RegeneratePrivateLinkUseCase {}

class _MockRevoke extends Mock implements RevokePrivateLinkUseCase {}

const _offline = NoConnectionFailure(source: 'test');

final _preview = PrivateLinkPreviewActive(
  title: 'Sunday hike',
  startAt: DateTime.utc(2026, 12, 6, 5),
  organizerName: 'Aru',
);

final Finder _loadingButton = find.byWidgetPredicate(
  (widget) => widget is KezinButton && widget.loading,
);

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      theme: KezinTheme.light(),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        ClientEventsLocalizations.delegate,
        DesignSystemLocalizations.delegate,
        SharedLocalizations.delegate,
      ],
      supportedLocales: ClientEventsLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
  await tester.pump();
}

void main() {
  usePackageAssets();

  setUpAll(() {
    registerFallbackValue(const PrivateLinkTokenParams('x'));
    registerFallbackValue(const PrivateLinkParams('x'));
  });

  group('PrivateInviteBloc retry', () {
    late _MockPreview preview;

    setUp(() => preview = _MockPreview());

    PrivateInviteBloc build() {
      final bloc = PrivateInviteBloc('t-1', preview, _MockRedeem());
      addTearDown(bloc.close);
      return bloc;
    }

    test(
      'keeps the failure while the reload runs, clears it on success',
      () async {
        when(() => preview(any()))
            .thenAnswer((_) async => const Left(_offline));
        final bloc = build()..add(const PrivateInviteEvent.started());
        await bloc.stream.firstWhere((state) => !state.loading);
        expect(bloc.state.loadFailure, _offline);

        final reload = Completer<Either<Failure, PrivateLinkPreview>>();
        when(() => preview(any())).thenAnswer((_) => reload.future);
        bloc.add(const PrivateInviteEvent.started());
        await bloc.stream.firstWhere((state) => state.loading);
        expect(bloc.state.loadFailure, _offline);

        reload.complete(Right(_preview));
        await bloc.stream.firstWhere((state) => !state.loading);
        expect(bloc.state.loadFailure, isNull);
        expect(bloc.state.preview, _preview);
      },
    );

    testWidgets('Retry keeps the error view with its button loading', (
      tester,
    ) async {
      when(() => preview(any())).thenAnswer((_) async => const Left(_offline));
      final bloc = PrivateInviteBloc('t-1', preview, _MockRedeem())
        ..add(const PrivateInviteEvent.started());
      addTearDown(() => unawaited(bloc.close()));
      await _pump(
        tester,
        BlocProvider.value(
          value: bloc,
          child: PrivateInviteView(onJoin: () {}, onBack: () {}),
        ),
      );
      await tester.pump();
      expect(find.text('Could not load the link'), findsOneWidget);

      final reload = Completer<Either<Failure, PrivateLinkPreview>>();
      when(() => preview(any())).thenAnswer((_) => reload.future);
      await tester.tap(find.text('Try again'));
      await tester.pump();

      expect(find.text('Could not load the link'), findsOneWidget);
      expect(_loadingButton, findsOneWidget);

      reload.complete(Right(_preview));
      await tester.pump();
      await tester.pump();
      expect(find.text('Could not load the link'), findsNothing);
      expect(find.text('Sunday hike'), findsOneWidget);
    });
  });

  group('PrivateLinkBloc retry', () {
    late _MockGet get;

    setUp(() => get = _MockGet());

    PrivateLinkBloc build() {
      final bloc = PrivateLinkBloc(
        'e-1',
        get,
        _MockCreate(),
        _MockUpdate(),
        _MockRegenerate(),
        _MockRevoke(),
      );
      addTearDown(bloc.close);
      return bloc;
    }

    test(
      'keeps the failure while the reload runs, clears it on success',
      () async {
        when(() => get(any())).thenAnswer((_) async => const Left(_offline));
        final bloc = build()..add(const PrivateLinkEvent.started());
        await bloc.stream.firstWhere((state) => !state.loading);
        expect(bloc.state.loadFailure, _offline);

        final reload = Completer<Either<Failure, PrivateLink?>>();
        when(() => get(any())).thenAnswer((_) => reload.future);
        bloc.add(const PrivateLinkEvent.started());
        await bloc.stream.firstWhere((state) => state.loading);
        expect(bloc.state.loadFailure, _offline);

        reload.complete(const Right(null));
        await bloc.stream.firstWhere((state) => !state.loading);
        expect(bloc.state.loadFailure, isNull);
      },
    );

    testWidgets('Retry keeps the error view with its button loading', (
      tester,
    ) async {
      when(() => get(any())).thenAnswer((_) async => const Left(_offline));
      final bloc = PrivateLinkBloc(
        'e-1',
        get,
        _MockCreate(),
        _MockUpdate(),
        _MockRegenerate(),
        _MockRevoke(),
      )..add(const PrivateLinkEvent.started());
      addTearDown(() => unawaited(bloc.close()));
      await _pump(
        tester,
        BlocProvider.value(value: bloc, child: const PrivateLinkView()),
      );
      await tester.pump();
      expect(find.text('Could not load the link'), findsOneWidget);

      final reload = Completer<Either<Failure, PrivateLink?>>();
      when(() => get(any())).thenAnswer((_) => reload.future);
      await tester.tap(find.text('Try again'));
      await tester.pump();

      expect(find.text('Could not load the link'), findsOneWidget);
      expect(_loadingButton, findsOneWidget);

      reload.complete(const Right(null));
      await tester.pump();
      await tester.pump();
      expect(find.text('Could not load the link'), findsNothing);
      expect(find.text('No invite link yet'), findsOneWidget);
    });
  });
}
