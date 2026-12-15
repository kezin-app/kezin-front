import 'package:admin_app/src/unsaved/admin_leave_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/admin_navigation.dart';

class _MockForm extends Mock implements AdminUnsavedForm {}

void main() {
  AdminUnsavedChanges withForm({
    required String? location,
    bool dirty = true,
    bool visible = true,
  }) {
    final form = _MockForm();
    when(() => form.location).thenReturn(location);
    when(() => form.isDirty).thenReturn(dirty);
    when(() => form.isVisible).thenReturn(visible);
    return AdminUnsavedChanges(ask: (_) async => true)..register(form);
  }

  AdminLeaveKind? of(AdminUnsavedChanges unsaved, String from, String to) =>
      AdminLeaveRules.of(unsaved, Uri.parse(from), Uri.parse(to));

  const form = '/home/places/new';

  test('nothing is asked without unsaved input', () {
    final unsaved = withForm(location: form, dirty: false);

    expect(of(unsaved, form, '/home/places'), isNull);
    expect(of(unsaved, form, '/sign-in'), isNull);
  });

  test('going back from the form asks to discard', () {
    expect(
      of(withForm(location: form), form, '/home/places'),
      AdminLeaveKind.discard,
    );
  });

  test('opening another section asks about the switch', () {
    expect(
      of(withForm(location: form), form, '/home/users'),
      AdminLeaveKind.switchSection,
    );
  });

  test('a hidden draft does not hold up other sections', () {
    final unsaved = withForm(location: form, visible: false);

    expect(of(unsaved, '/home/users', '/home/compliance'), isNull);
    expect(of(unsaved, '/home/users', form), isNull);
  });

  test('an address that drops a hidden draft asks', () {
    expect(
      of(
        withForm(location: form, visible: false),
        '/home/users',
        '/home/places',
      ),
      AdminLeaveKind.discard,
    );
  });

  test('a screen opened over the form keeps it', () {
    const caseAddress = '/home/moderation/case/1';

    expect(
      of(
        withForm(location: caseAddress),
        caseAddress,
        '$caseAddress/more',
      ),
      isNull,
    );
  });

  test('leaving the shell or closing a dialog asks to discard', () {
    expect(
      of(withForm(location: form), form, '/sign-in'),
      AdminLeaveKind.discard,
    );
    expect(
      of(withForm(location: null), '/home/places', '/home/users'),
      AdminLeaveKind.discard,
    );
  });
}
