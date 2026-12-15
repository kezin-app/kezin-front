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
  String get placesColumnState => 'Состояние';

  @override
  String get placesColumnConfirmed => 'Данные подтверждены';

  @override
  String get placesColumnUpdated => 'Последнее изменение';

  @override
  String get placesColumnActions => 'Действия';

  @override
  String placesActionsSemantics(String name) {
    return 'Действия: $name';
  }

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

  @override
  String get placesAdd => 'Добавить место';

  @override
  String get placesEdit => 'Изменить';

  @override
  String get placesView => 'Открыть';

  @override
  String placesEditSemantics(String name) {
    return 'Изменить: $name';
  }

  @override
  String placesViewSemantics(String name) {
    return 'Открыть: $name';
  }

  @override
  String get placeFormBack => 'К местам';

  @override
  String get placeFormAddTitle => 'Новое место';

  @override
  String get placeFormEditTitle => 'Изменение места';

  @override
  String get placeFormLoading => 'Загрузка места';

  @override
  String get placeFormLoadErrorTitle => 'Не удалось загрузить место';

  @override
  String get placeFormMissingDescription =>
      'Вернитесь к списку и выберите другое место.';

  @override
  String get placeFormReadOnlyRole =>
      'Ваша роль позволяет читать каталог, но не менять его.';

  @override
  String get placeFormArchivedNotice =>
      'Место в архиве. Верните его из списка, чтобы изменить.';

  @override
  String get placeFormConfirmationNotice =>
      'Если изменить часы, исключения или правила доступа, дата подтверждения станет сегодняшней.';

  @override
  String get placeFormOrganizersNotice =>
      'Сервер уведомит организаторов ближайших встреч, которые выходят за новые часы, и запишет каждое изменение с вашим именем и временем.';

  @override
  String get placeFormSectionBasics => 'Вид и расположение';

  @override
  String get placeFormSectionTexts => 'Тексты';

  @override
  String get placeFormSectionLocation => 'Адрес и точка на карте';

  @override
  String get placeFormSectionHours => 'Часы работы';

  @override
  String get placeFormSectionAccess => 'Правила доступа';

  @override
  String get placeFormSubtype => 'Подтип';

  @override
  String get placeFormCity => 'Город';

  @override
  String get placeFormDistrict => 'Район';

  @override
  String get placeFormDistrictHelper =>
      'Оставьте пустым: район определится по точке на карте.';

  @override
  String get placeFormLanguageRu => 'RU';

  @override
  String get placeFormLanguageKk => 'KK';

  @override
  String get placeFormLanguageEn => 'EN';

  @override
  String get placeFormName => 'Название';

  @override
  String get placeFormShortDescription => 'Краткое описание';

  @override
  String get placeFormDescription => 'Описание';

  @override
  String get placeFormHowToGet => 'Как добраться';

  @override
  String get placeFormTips => 'Советы';

  @override
  String get placeFormTextHelper =>
      'Сначала напишите русский текст; казахский и английский необязательны и автоматически не переводятся.';

  @override
  String get placeFormAddress => 'Адрес';

  @override
  String get placeFormChooseOnMap => 'Выбрать на карте';

  @override
  String placeFormPoint(String lat, String lng) {
    return 'Точка на карте: $lat, $lng';
  }

  @override
  String get placeFormPointMissing => 'Точка на карте ещё не выбрана.';

  @override
  String get placeFormPickerTitle => 'Выбрать место';

  @override
  String get placeFormPickerSearch => 'Название или адрес';

  @override
  String get placeFormPickerSearchHint => 'Введите хотя бы две буквы';

  @override
  String get placeFormPickerEmpty => 'Ничего не найдено.';

  @override
  String placeFormPickerCoordinates(String lat, String lng) {
    return '$lat, $lng';
  }

  @override
  String get placeFormPickerSelected => 'Выбранное место';

  @override
  String get placeFormPickerChoose => 'Выбрать это место';

  @override
  String get placeFormPickerErrorTitle => 'Поиск не удался';

  @override
  String get placeFormPickerErrorMessage => 'Попробуйте ещё раз чуть позже.';

  @override
  String get placeFormPickerConfirm => 'Готово';

  @override
  String get placeFormPickerEmptyValue => 'Выбрать';

  @override
  String get placeFormHoursTitle => 'Часы по дням недели';

  @override
  String get placeFormHoursHelper =>
      'Добавьте интервалы, когда место открыто. День без интервалов считается выходным. Время закрытия раньше открытия значит «после полуночи».';

  @override
  String get placeFormDayClosed => 'Закрыто';

  @override
  String get placeFormAddInterval => 'Добавить интервал';

  @override
  String placeFormAddIntervalSemantics(String day) {
    return 'Добавить интервал: $day';
  }

  @override
  String get placeFormOpens => 'Открывается';

  @override
  String get placeFormCloses => 'Закрывается';

  @override
  String placeFormRemoveInterval(String day) {
    return 'Удалить интервал: $day';
  }

  @override
  String get placeWeekdayMonday => 'Понедельник';

  @override
  String get placeWeekdayTuesday => 'Вторник';

  @override
  String get placeWeekdayWednesday => 'Среда';

  @override
  String get placeWeekdayThursday => 'Четверг';

  @override
  String get placeWeekdayFriday => 'Пятница';

  @override
  String get placeWeekdaySaturday => 'Суббота';

  @override
  String get placeWeekdaySunday => 'Воскресенье';

  @override
  String get placeFormExceptionsTitle => 'Исключения';

  @override
  String get placeFormExceptionsHelper =>
      'Даты, в которые часы отличаются от обычной недели: праздник, выходной, другие часы.';

  @override
  String get placeFormAddException => 'Добавить исключение';

  @override
  String get placeFormExceptionDate => 'Дата исключения';

  @override
  String get placeFormExceptionClosed => 'Закрыто в этот день';

  @override
  String get placeFormExceptionNote => 'Примечание';

  @override
  String get placeFormRemoveException => 'Удалить исключение';

  @override
  String get placeFormSeasonText => 'Сезон';

  @override
  String get placeFormSeasonStart => 'Начало сезона';

  @override
  String get placeFormSeasonEnd => 'Конец сезона';

  @override
  String get placeFormEntryText => 'Вход';

  @override
  String get placeFormPassRequired => 'Нужен пропуск';

  @override
  String get placeFormCategories => 'Категории встреч';

  @override
  String get placeFormCategoriesAdd => 'Добавить категорию';

  @override
  String get placeFormSave => 'Сохранить';

  @override
  String get placeFormConfirm => 'Данные по-прежнему верны';

  @override
  String get placeFormSaved => 'Место сохранено';

  @override
  String get placeFormConfirmed => 'Дата подтверждения теперь сегодняшняя';

  @override
  String get placeFormSaveErrorTitle => 'Место не сохранено';

  @override
  String get placeFormConfirmErrorTitle => 'Дату не удалось подтвердить';

  @override
  String get placeFormIssuesSummary =>
      'В некоторых полях нужны исправления. Они отмечены в форме.';

  @override
  String get placeFormIssueRequired => 'Это поле обязательно.';

  @override
  String get placeFormIssueTooLong => 'Текст слишком длинный.';

  @override
  String get placeFormIssueRussianMissing => 'Сначала напишите русский текст.';

  @override
  String get placeFormIssueInvalid => 'Это значение не подходит.';

  @override
  String get placeFormErrorChanged =>
      'Пока вы редактировали это место, его изменил другой сотрудник, поэтому ничего не сохранено. Введенные данные остались в форме. Запишите свои изменения, откройте место заново и внесите их в текущую версию.';

  @override
  String get placeFormErrorArchived =>
      'Место в архиве. Верните его, чтобы изменить.';

  @override
  String get placeFormErrorKindFields =>
      'Для заведения нужны часы работы, для места на природе — правила доступа.';

  @override
  String get placeFormErrorHours =>
      'Часы работы или исключения заданы неверно.';

  @override
  String get placeFormErrorPhoto => 'Фотография места не принята.';

  @override
  String get placeFormErrorPhotoAlt =>
      'У каждой фотографии нужен альтернативный текст на русском, казахском и английском.';

  @override
  String get placeFormErrorCatalog =>
      'Города, района или категории нет в каталоге.';

  @override
  String get placeFormErrorValidation =>
      'Некоторые значения не подходят. Просмотрите форму и повторите.';

  @override
  String get placeFormSectionPhotos => 'Фотографии';

  @override
  String get placeFormPhotosHelper =>
      'До 10 фотографий в форматах JPEG, PNG или HEIC, каждая до 10 МБ. Первая фотография — обложка. Для каждой нужен альтернативный текст на русском, казахском и английском.';

  @override
  String get placeFormPhotosFull =>
      'У места 10 фотографий. Удалите одну, чтобы добавить другую.';

  @override
  String get placeFormPhotoUploadLabel => 'Добавить фотографию';

  @override
  String get placeFormPhotoUploadHint =>
      'Перетащите файл сюда или выберите его';

  @override
  String get placeFormPhotoChoose => 'Выбрать файл';

  @override
  String get placeFormPhotoRequirements => 'JPEG, PNG или HEIC, до 10 МБ';

  @override
  String get placeFormPhotoUploading => 'Загрузка фотографии';

  @override
  String get placeFormPhotoRetry => 'Повторить';

  @override
  String get placeFormPhotoDismiss => 'Закрыть';

  @override
  String get placeFormPhotoCover => 'Обложка';

  @override
  String placeFormPhotoPosition(int position, int count) {
    return 'Фотография $position из $count';
  }

  @override
  String get placeFormPhotoAlt => 'Альтернативный текст';

  @override
  String get placeFormPhotoAltHelper =>
      'Опишите фотографию для тех, кто пользуется программой чтения с экрана.';

  @override
  String get placeFormPhotoAltMissing =>
      'Напишите альтернативный текст на русском, казахском и английском.';

  @override
  String placeFormPhotoMoveUp(int position) {
    return 'Поднять фотографию $position';
  }

  @override
  String placeFormPhotoMoveDown(int position) {
    return 'Опустить фотографию $position';
  }

  @override
  String placeFormPhotoRemove(int position) {
    return 'Удалить фотографию $position';
  }

  @override
  String placeFormPhotoDrag(int position) {
    return 'Перетащите фотографию $position, чтобы изменить порядок';
  }

  @override
  String get placeFormPhotoErrorTooLarge => 'Файл больше 10 МБ.';

  @override
  String get placeFormPhotoErrorFormat => 'Выберите файл JPEG, PNG или HEIC.';

  @override
  String get placeFormPhotoErrorUnreadable =>
      'Файл не удалось прочитать как изображение.';

  @override
  String get placeFormPhotoErrorMissing =>
      'Файл не дошёл до сервера. Повторите.';

  @override
  String get placeFormPhotoErrorUnavailable =>
      'Хранилище фотографий недоступно. Повторите чуть позже.';
}
