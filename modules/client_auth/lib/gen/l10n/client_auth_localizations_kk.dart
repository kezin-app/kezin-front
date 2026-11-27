// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_auth_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientAuthLocalizationsKk extends ClientAuthLocalizations {
  ClientAuthLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get authTitle => 'Кіру';

  @override
  String get authPhoneHeadline => 'Телефон нөміріңізді енгізіңіз';

  @override
  String get authPhoneDescription => '6 таңбалы кодты SMS арқылы жібереміз.';

  @override
  String get authPhoneLabel => 'Телефон нөмірі';

  @override
  String get authPhonePlaceholder => '777 000 00 00';

  @override
  String get authPhoneInvalid => 'Нөмірді толық енгізіңіз';

  @override
  String get authCountryTitle => 'Ел';

  @override
  String get authGetCode => 'Код алу';

  @override
  String get authCodeTitle => 'Кодты енгізіңіз';

  @override
  String authCodeSentTo(String phone) {
    return '$phone нөміріне 6 таңбалы код жібердік';
  }

  @override
  String get authCodeLabel => 'SMS-тегі код';

  @override
  String get authCodeSubmit => 'Жалғастыру';

  @override
  String authCodeWrong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Код қате. $count әрекет қалды.',
      zero: 'Код қате. Әрекет қалмады.',
    );
    return '$_temp0';
  }

  @override
  String get authCodeWrongNoCount => 'Код қате.';

  @override
  String get authCodeExpired => 'Кодтың мерзімі өтті. Жаңасын сұраңыз.';

  @override
  String get authCodeInvalidated => 'Қате әрекет тым көп. Жаңа код сұраңыз.';

  @override
  String get authResend => 'Кодты қайта жіберу';

  @override
  String authResendIn(String time) {
    return '$time кейін қайта жіберу';
  }

  @override
  String get authDeliveryFailed =>
      'Кодты жіберу мүмкін болмады. Кейінірек қайталап көріңіз.';

  @override
  String get authLimitTitle => 'Әрекет тым көп';

  @override
  String authLimitNumberMessage(String time) {
    return 'Бұл нөмір үшін кодтар шегіне жетті. Жаңа кодты $time уақытында сұрауға болады.';
  }

  @override
  String authLimitDeviceMessage(String time) {
    return 'Бұл құрылғыдан тым көп код сұралды. Жаңа кодты $time уақытында сұрауға болады.';
  }

  @override
  String authLimitTooEarlyMessage(String time) {
    return 'Жаңа кодты $time уақытында сұрауға болады.';
  }

  @override
  String authLimitTimer(String time) {
    return '$time кейін қайталау';
  }

  @override
  String get authLimitReady => 'Жаңа кодты сұрауға болады';

  @override
  String get authLimitRetry => 'Қайталау';

  @override
  String get authLimitBack => 'Нөмір енгізуге оралу';

  @override
  String get authRegistrationTitle => 'Тіркелу жақында қосылады';

  @override
  String get authRegistrationDescription =>
      'Бұл нөмірдің Kezin-де әлі аккаунты жоқ. Аккаунт ашу қолданбаның келесі нұсқасында қосылады.';

  @override
  String get authRegistrationBack => 'Қолданбаға оралу';
}
