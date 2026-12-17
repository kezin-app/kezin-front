import 'dart:convert';
import 'dart:io';

import 'package:client_events/src/common/config/di/client_events_brand_module.dart';
import 'package:client_events/src/common/invitations/domain/repositories/invitation_repository.dart';
import 'package:client_events/src/common/invitations/domain/repositories/system_share.dart';
import 'package:client_events/src/features/event_page/domain/usecases/share_event_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements InvitationRepository {}

class _MockShare extends Mock implements SystemShare {}

class _Module extends ClientEventsBrandModule {}

/// The public web address of the product reaches the use cases from the
/// brand. The links shared today stay the same: it is
/// the value of the production brand file.
void main() {
  test(
    'the web address of the brand module is the one of the production brand',
    () {
      expect(
        _Module().publicWebUrl,
        _productionBrand()['BRAND_WEB_URL'],
      );
    },
  );

  test('a guest shares the public link of the production brand', () async {
    final share = _MockShare();
    when(
      () => share.share(
        text: any(named: 'text'),
        subject: any(named: 'subject'),
      ),
    ).thenAnswer((_) async => const Right(unit));
    final useCase = ShareEventUseCase(
      _MockRepository(),
      share,
      _Module().publicWebUrl,
    );

    await useCase(
      const ShareEventParams(
        eventId: 'e-1',
        title: 'Chess',
        isGuest: true,
        languageCode: 'kk',
      ),
    );

    verify(
      () => share.share(
        text: 'Chess\n${_productionBrand()['BRAND_WEB_URL']}/kk/e/e-1',
        subject: 'Chess',
      ),
    ).called(1);
  });
}

/// The production brand file, found from the working directory upwards.
Map<String, Object?> _productionBrand() {
  var directory = Directory.current.absolute;
  while (true) {
    final file = File('${directory.path}/config/brand/brand.production.json');
    if (file.existsSync()) {
      return jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    }
    final parent = directory.parent;
    if (parent.path == directory.path) {
      fail('config/brand/brand.production.json not found');
    }
    directory = parent;
  }
}
