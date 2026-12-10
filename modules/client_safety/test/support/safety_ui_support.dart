import 'package:client_safety/client_safety.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart' show sl;
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A phone tall enough to lay out a whole form without scrolling, so a tap
/// on its last button reaches it.
const tallPhone = Size(360, 2400);

const member = ClientViewer.signedIn();
const guest = ClientViewer.guest;

/// The restricted accounts that still open their decision and appeal
/// (BRQ-11 4.2: the reported user can receive the decision and appeal).
const suspended = ClientViewer.suspended(reason: 'Spam');
const banned = ClientViewer.banned(reason: 'Harassment');

/// Words the product never uses (project rule 4).
final forbiddenWords = {
  'en': RegExp('verified|safe|checked', caseSensitive: false),
  'ru': RegExp('проверен|безопасн', caseSensitive: false),
  'kk': RegExp('тексерілген|қауіпсіз', caseSensitive: false),
};

/// The forbidden words of a language.
RegExp forbiddenFor(String language) =>
    forbiddenWords[language] ?? RegExp(r'^\b$');

Future<ClientSafetyLocalizations> l10nOf([
  Locale locale = const Locale('en'),
]) => ClientSafetyLocalizations.delegate.load(locale);

FakeSafetyServer get server => sl<FakeSafetyServer>();

Future<ClientFakeEnvironment> startEnv(
  WidgetTester tester,
  ClientViewer viewer,
) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  return env;
}

Future<ClientTestRouter> pumpSafety(
  WidgetTester tester,
  String path, {
  Locale locale = const Locale('en'),
  Size size = clientPhoneSize,
  double textScale = 1.0,
}) => pumpClientRoutes(
  tester,
  routes: clientSafetyRoutes,
  path: path,
  locale: locale,
  size: size,
  textScale: textScale,
);

/// The button whose label is [label].
Finder buttonLabelled(String label) => find.byWidgetPredicate(
  (widget) => widget is KezinButton && widget.label == label,
  description: 'KezinButton "$label"',
);

/// Types [text] into the only widget of [type] (a text field or area).
Future<void> enterIn(WidgetTester tester, Type type, String text) async {
  final field = find.descendant(
    of: find.byType(type),
    matching: find.byType(EditableText),
  );
  await tester.enterText(field, text);
  await tester.pump();
}

/// The text of every `Text` on screen, joined (for a forbidden-word scan).
String allText(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(find.byType(Text)))
    text.data ?? '',
].join('\n');

String longText(String seed, int length) =>
    List.filled(length ~/ seed.length + 1, seed).join().substring(0, length);

/// A snackbar message (the design-system snackbar is a `SnackBar`).
Finder snackbarWith(String text) => find.text(text);
