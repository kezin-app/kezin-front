import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The history of a browser tab, kept from what the app reports to the
/// engine: a new address is pushed, a replacing one takes the current entry.
class BrowserHistory {
  /// Loads [address], as a tab does before the app starts.
  BrowserHistory(this._tester, String address) : entries = [address] {
    _tester.platformDispatcher.defaultRouteNameTestValue = address;
    _tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.navigation,
      _handle,
    );
    addTearDown(() {
      _tester.platformDispatcher.clearDefaultRouteNameTestValue();
      _tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.navigation,
        null,
      );
    });
  }

  final WidgetTester _tester;
  final List<String> entries;
  int _index = 0;

  String get address => entries[_index];

  int get position => _index;

  /// Browser Back: the engine reports the address of the previous entry.
  Future<void> back() => _tester.binding.handlePushRoute(entries[--_index]);

  Future<Object?> _handle(MethodCall call) async {
    if (call.method != 'routeInformationUpdated') return null;
    final arguments = call.arguments as Map<Object?, Object?>;
    final uri = '${arguments['uri']}';
    if (arguments['replace'] == true) {
      entries[_index] = uri;
    } else {
      entries
        ..removeRange(_index + 1, entries.length)
        ..add(uri);
      _index++;
    }
    return null;
  }
}
