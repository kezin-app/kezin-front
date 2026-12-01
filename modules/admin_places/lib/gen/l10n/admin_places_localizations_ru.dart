// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_places_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AdminPlacesLocalizationsRu extends AdminPlacesLocalizations {
  AdminPlacesLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get placesTitle => 'Места';

  @override
  String get placesDescription =>
      'Каталог популярных мест, которые организаторы выбирают для своих встреч.';

  @override
  String get placesTableLabel => 'Таблица мест';

  @override
  String get placesArchiveNotice =>
      'Архивное место исчезает из выбора. У встреч, которые его уже используют, адрес сохраняется.';

  @override
  String get placesRefresh => 'Обновить';

  @override
  String get placesRetry => 'Повторить';

  @override
  String get placesFilterAll => 'Все';

  @override
  String get placesFilterActive => 'Активные';

  @override
  String get placesFilterArchived => 'В архиве';

  @override
  String get placesFilterNotConfirmed => 'Только не подтверждавшиеся 90 дней';

  @override
  String get placesColumnName => 'Название';

  @override
  String get placesColumnKind => 'Вид';

  @override
  String get placesColumnSubtype => 'Подтип';

  @override
  String get placesColumnDistrict => 'Район';

  @override
  String get placesColumnState => 'Состояние';

  @override
  String get placesColumnConfirmed => 'Данные';

  @override
  String get placesColumnUpdated => 'Последнее изменение';

  @override
  String get placesColumnActions => 'Действия';

  @override
  String get placeKindNature => 'Природа';

  @override
  String get placeKindVenue => 'Заведение';

  @override
  String get placeSubtypeMountain => 'Гора';

  @override
  String get placeSubtypeTrail => 'Маршрут';

  @override
  String get placeSubtypePark => 'Парк';

  @override
  String get placeSubtypeLake => 'Озеро';

  @override
  String get placeSubtypeCafe => 'Кафе';

  @override
  String get placeSubtypeAnticafe => 'Антикафе';

  @override
  String get placeSubtypeSportsHall => 'Спортзал';

  @override
  String get placeSubtypeStudio => 'Студия';

  @override
  String get placeSubtypeOther => 'Другое';

  @override
  String get placeStateActive => 'Активно';

  @override
  String get placeStateArchived => 'В архиве';

  @override
  String placeConfirmedOn(String date) {
    return 'Данные подтверждены $date';
  }

  @override
  String get placeNeverConfirmed => 'Данные ещё не подтверждались';

  @override
  String get placeNotConfirmed90Days => 'Не подтверждались 90 дней';

  @override
  String get placesEmptyTitle => 'Нет мест';

  @override
  String get placesEmptyDescription => 'Нет мест, подходящих под эти фильтры.';

  @override
  String get placesErrorTitle => 'Не удалось загрузить места';

  @override
  String get placesErrorDescription => 'Попробуйте ещё раз чуть позже.';

  @override
  String get placesOfflineTitle => 'Нет соединения';

  @override
  String get placesOfflineDescription =>
      'Подключитесь к интернету и повторите.';

  @override
  String placesPagination(int page, int pages) {
    return 'Страница $page из $pages';
  }

  @override
  String get placesArchive => 'В архив';

  @override
  String get placesRestore => 'Вернуть';

  @override
  String placesArchiveSemantics(String name) {
    return 'Отправить в архив: $name';
  }

  @override
  String placesRestoreSemantics(String name) {
    return 'Вернуть из архива: $name';
  }

  @override
  String get placesArchiveTitle => 'Отправить место в архив?';

  @override
  String get placesArchiveDescription =>
      'Место исчезнет из выбора. У встреч, которые его уже используют, адрес и карточка места сохранятся.';

  @override
  String get placesRestoreTitle => 'Вернуть место из архива?';

  @override
  String get placesRestoreDescription => 'Место снова появится в выборе.';

  @override
  String get placesReasonLabel => 'Причина';

  @override
  String get placesReasonHelper =>
      'От 5 до 1000 символов. Сервер запишет её в журнал с вашим именем и временем.';

  @override
  String get placesReasonError => 'Введите от 5 до 1000 символов.';

  @override
  String get placesCancel => 'Отмена';

  @override
  String get placesArchived => 'Место отправлено в архив';

  @override
  String get placesRestored => 'Место возвращено из архива';

  @override
  String get placesActionErrorTitle => 'Изменение не сохранено';

  @override
  String get placesError => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get placesErrorForbidden => 'Ваша роль не позволяет менять места.';

  @override
  String get placesErrorNotFound => 'Этого места больше нет.';

  @override
  String get placesErrorArchived => 'Это место уже в архиве.';

  @override
  String get placesErrorNotArchived => 'Этого места нет в архиве.';

  @override
  String get placesErrorReason =>
      'Исправьте причину: нужно от 5 до 1000 символов.';

  @override
  String get placesErrorSort => 'Такая сортировка недоступна.';
}
