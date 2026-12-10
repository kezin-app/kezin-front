import 'package:client_app/app/app.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/client_app/client_app_pump.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/client_app/client_app_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('chain', (tester) async {
    final app = await pumpClientApp(tester, app: const App());
    await tapMainTab(tester, 'Notifications');
    await tapVisible(tester, find.text('Already have an account? Sign in'));
    debugPrint('CHAIN1 ${app.routeChain}');
    await signInThroughTheApp(tester);
    debugPrint('AFTER-SIGNIN ${app.routeChain}');
    await tester.pump(const Duration(seconds: 1));
    debugPrint('AFTER-PUMP');
    for (final e in find.byType(Row).evaluate()) {
      final box = e.renderObject! as RenderBox;
      if (box.size.width <= 24 && box.size.height == 48) {
        final chain = <String>[];
        e.visitAncestorElements((a) {
          chain.add(a.widget.runtimeType.toString());
          return chain.length < 12;
        });
        debugPrint('ROW24 ${box.size} ${chain.join(' < ')}');
      }
    }
  });
}
