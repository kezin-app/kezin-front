import 'dart:async';

import 'package:client_preferences/src/common/config/constants/client_preferences_constants.dart';
import 'package:client_preferences/src/common/domain/interface_language_sync.dart';
import 'package:client_preferences/src/features/user_preferences/data/datasources/user_preferences_local_data_source.dart';
import 'package:client_preferences/src/features/user_preferences/domain/repositories/user_preferences_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Singleton(as: UserPreferencesRepository)
class UserPreferencesRepositoryImpl implements UserPreferencesRepository {
  UserPreferencesRepositoryImpl(
    this._localDataSource,
    this._languageSync,
  );
  final UserPreferencesLocalDataSource _localDataSource;
  final InterfaceLanguageSync _languageSync;

  @override
  FutureEither<UserTheme?> getTheme() async {
    try {
      return Right(await _readLocalTheme());
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '$runtimeType.getTheme'));
    }
  }

  @override
  FutureEither<UserLanguage?> getLanguage() async {
    try {
      return Right(await _readLocalLanguage());
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '$runtimeType.getLanguage'));
    }
  }

  @override
  FutureEither<void> setTheme(UserTheme theme) async {
    try {
      // The contract has no theme setting: it stays on the device
      // (Story 102.5, D3).
      await _writeLocalTheme(theme);
      return const Right(null);
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '$runtimeType.setTheme'));
    }
  }

  @override
  FutureEither<void> setLanguage(UserLanguage? language) async {
    try {
      // Null is "system default": nothing is stored (BRQ-02 R11).
      await (language == null
          ? _localDataSource.removeUserPreference(
              key: ClientPreferencesConstants.localeStorageKey,
            )
          : _writeLocalLanguage(language));
      unawaited(_pushLanguage(language));
      return const Right(null);
    } on Exception catch (e) {
      return Left(await e.toFailure(source: '$runtimeType.setLanguage'));
    }
  }

  /// The choice goes to `users_update_settings`; a guest, or no connection,
  /// keeps the choice on the device only.
  Future<void> _pushLanguage(UserLanguage? language) async {
    // A failure is ignored: the choice stays on the device.
    await _languageSync.push(language?.languageCode);
  }

  Future<UserLanguage?> _readLocalLanguage() async {
    final value = await _localDataSource.getUserPreference(
      key: ClientPreferencesConstants.localeStorageKey,
    );
    if (value == null) {
      return null;
    }
    return UserLanguage.fromLanguageCode(value);
  }

  Future<void> _writeLocalLanguage(UserLanguage language) =>
      _localDataSource.setUserPreference(
        key: ClientPreferencesConstants.localeStorageKey,
        value: language.name,
      );

  Future<UserTheme?> _readLocalTheme() async {
    final value = await _localDataSource.getUserPreference(
      key: ClientPreferencesConstants.themeModeStorageKey,
    );
    if (value == null) {
      return null;
    }
    return UserTheme.values.byName(value);
  }

  Future<void> _writeLocalTheme(UserTheme theme) =>
      _localDataSource.setUserPreference(
        key: ClientPreferencesConstants.themeModeStorageKey,
        value: theme.name,
      );
}
