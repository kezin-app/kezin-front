import 'package:client_events/src/features/event_editor/data/mappers/photos_alt_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the first description that is not blank is the one of all photos', () {
    expect(sharedPhotosAltText([null, '  ', ' Summit ', 'Lake']), 'Summit');
  });

  test('photos without a description have none', () {
    expect(sharedPhotosAltText([null, '']), '');
    expect(sharedPhotosAltText(const []), '');
  });
}
