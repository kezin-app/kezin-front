// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_attendance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientAttendanceLocalizationsRu extends ClientAttendanceLocalizations {
  ClientAttendanceLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get eventQrTitle => 'QR-код встречи';

  @override
  String get eventQrHint => 'Покажите этот код участникам на месте встречи.';

  @override
  String eventQrMarked(int marked, int total) {
    return 'Отмечено $marked из $total';
  }

  @override
  String eventQrWindow(DateTime from, DateTime to) {
    final intl.DateFormat fromDateFormat = intl.DateFormat(
      'd MMM, HH:mm',
      localeName,
    );
    final String fromString = fromDateFormat.format(from);
    final intl.DateFormat toDateFormat = intl.DateFormat(
      'd MMM, HH:mm',
      localeName,
    );
    final String toString = toDateFormat.format(to);

    return 'Код действует с $fromString до $toString.';
  }

  @override
  String get eventQrMarkManually => 'Отметить вручную';

  @override
  String get eventQrNotYetValid => 'Код пока не действует.';

  @override
  String get eventQrExpired => 'Код больше не действует.';

  @override
  String get eventQrLoadingTitle => 'Загружаем код';

  @override
  String get eventQrLoadingDescription => 'Это займёт мгновение.';

  @override
  String get eventQrUnavailableTitle => 'Код недоступен';

  @override
  String get eventQrUnavailableDescription =>
      'QR-код показывается только автору опубликованной встречи, которая не отменена.';

  @override
  String get eventQrOfflineTitle => 'Нет соединения';

  @override
  String get eventQrOfflineDescription =>
      'Подключитесь к интернету, чтобы показать код.';

  @override
  String get eventQrErrorTitle => 'Не удалось загрузить код';

  @override
  String get eventQrRetry => 'Повторить';

  @override
  String get eventQrBack => 'Назад';

  @override
  String get scannerTitle => 'Сканировать QR-код';

  @override
  String get scannerHint => 'Наведите камеру на QR-код автора встречи';

  @override
  String get scannerChecking => 'Отмечаем участие…';

  @override
  String get scannerDoneTitle => 'Вы отмечены';

  @override
  String get scannerDoneDescription => 'Ваше присутствие на встрече записано.';

  @override
  String get scannerDone => 'Готово';

  @override
  String get scannerAlreadyTitle => 'Уже отмечено';

  @override
  String get scannerAlreadyDescription =>
      'Ваше присутствие уже записано. Повторно ничего не добавлено.';

  @override
  String get scannerQueuedTitle => 'Отправится, когда появится сеть';

  @override
  String get scannerQueuedDescription =>
      'Отметка сохранена на телефоне и отправится, когда появится связь, пока код действует.';

  @override
  String get scannerOtherEventTitle => 'Этот код относится к другой встрече';

  @override
  String get scannerOtherEventDescription =>
      'Откройте страницу встречи, на которую пришли, и отсканируйте её код.';

  @override
  String get scannerNotYetValidTitle => 'Код пока не действует';

  @override
  String get scannerExpiredTitle => 'Код больше не действует';

  @override
  String get scannerWindowDescription =>
      'Код действует с 1 часа до начала и до 2 часов после окончания встречи. Автор может отметить вас сам.';

  @override
  String get scannerInvalidTitle => 'Это не код Kezin';

  @override
  String get scannerInvalidDescription =>
      'Отсканируйте QR-код, который автор показывает в приложении Kezin.';

  @override
  String get scannerOrganizerTitle => 'Вы автор встречи';

  @override
  String get scannerOrganizerDescription =>
      'Ваше присутствие записывается автоматически в начале встречи.';

  @override
  String get scannerNotJoinableTitle => 'С этим кодом нельзя записаться';

  @override
  String get scannerJoinStartedDescription =>
      'Встреча уже началась, запись через сканер закрыта. Автор может отметить вас сам.';

  @override
  String get scannerJoinApprovalDescription =>
      'Для этой встречи нужно подтверждение автора. Отправьте запрос на странице встречи.';

  @override
  String get scannerJoinRestrictionDescription =>
      'Эта встреча недоступна для вашего профиля.';

  @override
  String get scannerJoinInvitationDescription =>
      'Это приватная встреча. Записаться можно только по приглашению.';

  @override
  String get scannerJoinFullDescription => 'Мест на встрече не осталось.';

  @override
  String get scannerJoinGenderDescription =>
      'Укажите пол в форме записи на странице встречи и отсканируйте код снова.';

  @override
  String get scannerUnavailableTitle => 'Отметка недоступна';

  @override
  String get scannerUnavailableDescription =>
      'Сейчас этим кодом нельзя воспользоваться для этой встречи. Автор может отметить вас сам.';

  @override
  String get scannerErrorTitle => 'Не удалось отметить участие';

  @override
  String get scannerScanAgain => 'Сканировать снова';

  @override
  String get scannerBack => 'Назад';

  @override
  String get scannerPermissionTitle => 'Доступ к камере выключен';

  @override
  String get scannerPermissionDescription =>
      'Разрешите доступ к камере в настройках телефона, чтобы сканировать код. Или попросите автора отметить вас.';

  @override
  String get scannerOpenSettings => 'Открыть настройки';

  @override
  String get scannerJoinOfferTitle => 'Вы пока не участник';

  @override
  String get scannerJoinOfferDescription =>
      'Запишитесь на встречу и отметьтесь одним действием.';

  @override
  String get scannerJoinAndCheckIn => 'Записаться и отметиться';

  @override
  String get scannerCancel => 'Отмена';

  @override
  String get scannerJoinedTitle => 'Вы записаны и отмечены';

  @override
  String get scannerJoinedDescription =>
      'Теперь вы участник встречи, ваше присутствие записано.';

  @override
  String get checkOffTitle => 'Кто был';

  @override
  String get checkOffOrganizer => 'Автор';

  @override
  String checkOffMarked(int marked, int total) {
    return 'Отмечено $marked из $total';
  }

  @override
  String checkOffCame(int came, int total) {
    return 'Пришли $came из $total';
  }

  @override
  String get checkOffNotRecorded => 'Явка не отмечена';

  @override
  String get checkOffReadOnlyHint =>
      'Изменения закрыты. Чтобы исправить явку, обратитесь в модерацию.';

  @override
  String get checkOffDone => 'Готово';

  @override
  String get checkOffRemoveQrTitle => 'Снять отметку по QR?';

  @override
  String get checkOffRemoveQrDescription =>
      'Этот человек отметился сам, отсканировав код. Если снять отметку, запись о его присутствии будет удалена.';

  @override
  String get checkOffRemoveQrConfirm => 'Снять отметку';

  @override
  String get checkOffRemoveQrCancel => 'Оставить';

  @override
  String get checkOffLoadingTitle => 'Загружаем список';

  @override
  String get checkOffLoadingDescription => 'Это займёт мгновение.';

  @override
  String get checkOffNotOpenTitle => 'Пока закрыто';

  @override
  String get checkOffNotOpenDescription =>
      'Отмечать, кто пришёл, можно после начала встречи.';

  @override
  String get checkOffUnavailableTitle => 'Список недоступен';

  @override
  String get checkOffUnavailableDescription =>
      'Явка показывается только автору встречи, которая не отменена.';

  @override
  String get checkOffOfflineTitle => 'Нет соединения';

  @override
  String get checkOffOfflineDescription =>
      'Подключитесь к интернету, чтобы увидеть, кто пришёл.';

  @override
  String get checkOffErrorTitle => 'Не удалось загрузить список';

  @override
  String get checkOffRetry => 'Повторить';

  @override
  String get checkOffBack => 'Назад';
}
