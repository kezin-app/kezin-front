import 'package:client_chats/gen/assets.gen.dart';
import 'package:client_chats/gen/l10n/client_chats_localizations.dart';
import 'package:client_chats/src/common/presentation/extensions/client_chats_context_x.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('exposes generated localization and assets', (tester) async {
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: const [
          DefaultWidgetsLocalizations.delegate,
          ClientChatsLocalizations.delegate,
        ],
        child: Builder(
          builder: (context) {
            expect(context.l10n, isA<ClientChatsLocalizations>());
            expect(context.assets, same(Assets.clientChats));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });
}
