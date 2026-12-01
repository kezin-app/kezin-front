import 'dart:async';

import 'package:client_auth/src/features/registration/domain/analytics/registration_events.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_data.dart';
import 'package:client_auth/src/features/registration/domain/repositories/legal_documents_repository.dart';
import 'package:client_auth/src/features/registration/domain/rules/registration_documents.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Loads what the registration shows (BRQ-01 S5.1, S5.4): the current
/// legal documents and the cities and interests, in the interface
/// language [String] (`ru`, `kk` or `en`). Without a current version of
/// the choices the user made as a guest (kept on the device) come along, to
/// be preselected (BRQ-01 S2 step 3, AC11). Without a current version of
/// every consent document or without a city the registration cannot be
/// sent, so that is an [InvalidResponseFailure].
@lazySingleton
class LoadRegistrationDataUseCase extends UseCase<RegistrationData, String> {
  LoadRegistrationDataUseCase(
    this._legalDocuments,
    this._catalogs,
    this._guestChoices,
  );

  final LegalDocumentsRepository _legalDocuments;
  final CatalogRepository _catalogs;
  final GuestChoicesStore _guestChoices;

  @override
  FutureEither<RegistrationData> call(String params) async {
    try {
      return await _load(params);
    } on Object {
      // A repository must not throw; if one does, the retry state shows.
      return _failed(UnknownFailure(source: '$runtimeType'));
    }
  }

  FutureEither<RegistrationData> _load(String params) async {
    final (documents, cities, categories) = await (
      _legalDocuments.currentDocuments(languageCode: params),
      _catalogs.cities(languageCode: params),
      _catalogs.categories(languageCode: params),
    ).wait;
    final failure =
        documents.fold<Failure?>((failure) => failure, (_) => null) ??
        cities.fold<Failure?>((failure) => failure, (_) => null) ??
        categories.fold<Failure?>((failure) => failure, (_) => null);
    if (failure != null) return _failed(failure);

    final loadedDocuments = documents.getOrElse(() => const []);
    final loadedCities = cities.getOrElse(() => const []);
    final complete = RegistrationDocuments.allTypes.every(
      (type) => loadedDocuments.any((document) => document.type == type),
    );
    if (!complete || loadedCities.isEmpty) {
      return _failed(InvalidResponseFailure(source: '$runtimeType'));
    }
    final defaultCity = loadedCities.firstWhere(
      (city) => city.isDefault,
      orElse: () => loadedCities.first,
    );
    return Right(
      RegistrationData(
        documents: loadedDocuments,
        cities: loadedCities,
        categories: [...categories.getOrElse(() => const [])]
          ..sort((a, b) => a.position.compareTo(b.position)),
        defaultCityId: defaultCity.id,
        guestChoices: await _readGuestChoices(),
      ),
    );
  }

  /// The onboarding choices of the guest; unreadable storage reads as none.
  Future<GuestChoices> _readGuestChoices() async {
    try {
      return await _guestChoices.read();
    } on Object {
      return const GuestChoices();
    }
  }

  Either<Failure, RegistrationData> _failed(Failure failure) {
    unawaited(
      Analytics.track(LoadRegistrationDataUseCaseEvent.failure(failure)),
    );
    return Left(failure);
  }
}
