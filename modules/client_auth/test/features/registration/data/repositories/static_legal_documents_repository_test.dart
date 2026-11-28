import 'package:client_auth/src/features/registration/data/repositories/static_legal_documents_repository.dart';
import 'package:client_auth/src/features/registration/domain/entities/legal_document_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every document is at version 1.0, titled in the language', () async {
    final result = await StaticLegalDocumentsRepository().currentDocuments(
      languageCode: 'en',
    );
    final documents = result.getOrElse(() => throw StateError('failed'));

    expect([for (final d in documents) d.type], LegalDocumentType.values);
    expect(documents.every((document) => document.version == '1.0'), isTrue);
    expect(documents.first.title, 'Terms of Service');
  });

  test('an unknown language falls back to Russian', () async {
    final result = await StaticLegalDocumentsRepository().currentDocuments(
      languageCode: 'de',
    );

    expect(
      result.getOrElse(() => throw StateError('failed')).first.title,
      'Пользовательское соглашение',
    );
  });
}
