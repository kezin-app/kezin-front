import 'package:client_auth/src/features/registration/domain/entities/legal_document.dart';
import 'package:client_auth/src/features/registration/domain/entities/legal_document_type.dart';
import 'package:client_auth/src/features/registration/domain/repositories/legal_documents_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// INTERIM: stands in for `legal_documents_list_current` until the backend
/// legal_documents module exists (Story 101.3, D3). Like the backend's
/// static reader, every document is at version `1.0`. Titles fall back to
/// Russian.
@Singleton(as: LegalDocumentsRepository)
class StaticLegalDocumentsRepository implements LegalDocumentsRepository {
  static const _version = '1.0';
  static const _fallbackLanguage = 'ru';

  static const Map<LegalDocumentType, Map<String, String>> _titles = {
    LegalDocumentType.termsOfService: {
      'ru': 'Пользовательское соглашение',
      'kk': 'Пайдаланушы келісімі',
      'en': 'Terms of Service',
    },
    LegalDocumentType.privacyPolicy: {
      'ru': 'Политика конфиденциальности',
      'kk': 'Құпиялылық саясаты',
      'en': 'Privacy Policy',
    },
    LegalDocumentType.personalDataConsent: {
      'ru': 'Согласие на обработку персональных данных',
      'kk': 'Дербес деректерді өңдеуге келісім',
      'en': 'Consent to the processing of personal data',
    },
    LegalDocumentType.consentC5Marketing: {
      'ru': 'Согласие на получение рекламных сообщений',
      'kk': 'Жарнамалық хабарламалар алуға келісім',
      'en': 'Consent to receive marketing messages',
    },
  };

  @override
  FutureEither<List<LegalDocument>> currentDocuments({
    required String languageCode,
  }) async => Right([
    for (final MapEntry(key: type, value: titles) in _titles.entries)
      LegalDocument(
        type: type,
        version: _version,
        title: titles[languageCode] ?? titles[_fallbackLanguage] ?? '',
      ),
  ]);
}
