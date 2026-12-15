import 'package:admin_api/admin_api.dart';
import 'package:admin_places/src/features/place_form/data/mappers/place_form_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/place_form_fixtures.dart';

/// The version a save expects is the one the server sent, to the microsecond:
/// a rounded one would be refused as `PLACE_CHANGED` on every save. Run it
/// with `--platform chrome` as well, where the admin runs.
void main() {
  test('updated_at goes back to the server unchanged', () {
    const sent = '2026-11-20T08:15:30.123456Z';

    final body = natureDraft().toUpdateApi(DateTime.parse(sent).toUtc());

    expect(body.toJson()['expected_updated_at'], sent);
  });

  test('a replacement carries the same fields as a new place', () {
    final draft = natureDraft();
    final update = draft.toUpdateApi(DateTime.utc(2026)).toJson()
      ..remove('expected_updated_at');
    final create = draft.toApi().toJson();

    expect(update.keys, create.keys);
    expect(AdminPlaceUpsertRequest.fromJson(create).address, draft.address);
  });
}
