// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'admin_users_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AdminUsersLocalizationsRu extends AdminUsersLocalizations {
  AdminUsersLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get usersTitle => 'Пользователи';

  @override
  String get usersRefresh => 'Обновить';

  @override
  String get usersSearchHint => 'Телефон, имя, ID пользователя или ID события';

  @override
  String get usersSearch => 'Найти';

  @override
  String get usersSearchHelp =>
      'Поиск по телефону записывается в журнал доступа с замаскированным номером.';

  @override
  String get usersSearchByLabel => 'Искать по';

  @override
  String get usersSearchByAuto => 'Автоматически';

  @override
  String get usersSearchByPhone => 'Телефон';

  @override
  String get usersSearchByDisplayName => 'Имя';

  @override
  String get usersSearchByUserId => 'ID пользователя';

  @override
  String get usersSearchByEventId => 'ID события';

  @override
  String get usersFilters => 'Фильтры';

  @override
  String usersFiltersWithCount(int count) {
    return 'Фильтры ($count)';
  }

  @override
  String get usersFiltersSubtitle => 'Сузить список пользователей';

  @override
  String get usersFiltersReset => 'Сбросить';

  @override
  String get usersFiltersApply => 'Применить';

  @override
  String get usersFilterStatus => 'Статус пользователя';

  @override
  String get usersFilterStatusAll => 'Все статусы';

  @override
  String get usersFilterStatusActive => 'Активные';

  @override
  String get usersFilterStatusBlocked => 'Заблокированные';

  @override
  String get usersColumnName => 'Имя';

  @override
  String get usersColumnPhone => 'Телефон';

  @override
  String get usersColumnStatus => 'Статус';

  @override
  String get usersColumnRegistered => 'Регистрация';

  @override
  String get usersErasedName => 'Удалённый аккаунт';

  @override
  String get usersNoPhone => 'Нет телефона';

  @override
  String usersPhoneMasked(String last4) {
    return '•••• $last4';
  }

  @override
  String get usersStatusActive => 'Активен';

  @override
  String get usersStatusSuspended => 'Приостановлен';

  @override
  String get usersStatusBanned => 'Заблокирован';

  @override
  String get usersStatusDeletionRequested => 'Запрошено удаление';

  @override
  String get usersStatusDeleted => 'Удалён';

  @override
  String get usersEmptyTitle => 'Пользователи не найдены';

  @override
  String get usersEmptyDescription => 'Аккаунтов пока нет.';

  @override
  String get usersEmptyFilteredDescription =>
      'Ничего не подходит под этот поиск или фильтр. Проверьте текст и тип поиска.';

  @override
  String get usersErrorTitle => 'Не удалось загрузить пользователей';

  @override
  String get usersErrorDescription => 'Попробуйте ещё раз чуть позже.';

  @override
  String get usersOfflineTitle => 'Нет соединения';

  @override
  String get usersOfflineDescription =>
      'Проверьте соединение и попробуйте снова.';

  @override
  String get usersSearchRefusedTitle => 'Этот поиск выполнить нельзя';

  @override
  String get usersErrorSearchInvalid =>
      'Текст не подходит к типу поиска: телефон пишется с кодом страны (+7…), ID — это UUID, длина текста — до 100 символов.';

  @override
  String get usersRetry => 'Повторить';

  @override
  String get usersOpenUnavailable => 'Профиль пока недоступен.';

  @override
  String usersPagination(int page, int total) {
    return 'Страница $page из $total';
  }
}
