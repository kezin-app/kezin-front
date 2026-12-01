import 'package:equatable/equatable.dart';

/// The legal document types (`LegalDocumentType`, Q-LEGAL-1; BRQ-14 S2).
enum LegalDocumentType {
  termsOfService('terms_of_service'),
  privacyPolicy('privacy_policy'),
  personalDataConsent('personal_data_consent'),
  consentC2Location('consent_c2_location'),
  consentC5Marketing('consent_c5_marketing'),
  communityRules('community_rules'),
  organizerTerms('organizer_terms'),
  moderationPolicy('moderation_policy');

  const LegalDocumentType(this.value);

  final String value;
}

/// The state of a version (BRQ-14 4.6): a draft is edited, an announced
/// version waits for its effective date, an effective one is in force and a
/// superseded one was replaced.
enum LegalDocumentStatus {
  draft('draft'),
  announced('announced'),
  effective('effective'),
  superseded('superseded');

  const LegalDocumentStatus(this.value);

  final String value;
}

/// The languages of a document. KK and RU are authoritative; EN is a
/// courtesy translation (BRQ-14 S2 step 2, R4).
enum LegalLanguage {
  kk('kk', authoritative: true),
  ru('ru', authoritative: true),
  en('en', authoritative: false);

  const LegalLanguage(this.value, {required this.authoritative});

  final String value;
  final bool authoritative;
}

/// One version of a document with the state the server keeps
/// (`AdminLegalDocumentVersionSummary`). The dates are the server's.
final class LegalDocumentVersion extends Equatable {
  const LegalDocumentVersion({
    required this.versionId,
    required this.type,
    required this.version,
    required this.status,
    required this.requiresReconsent,
    required this.languages,
    required this.createdAt,
    this.announcedAt,
    this.effectiveAt,
    this.supersededAt,
  });

  final String versionId;
  final LegalDocumentType type;

  /// `major.minor`.
  final String version;
  final LegalDocumentStatus status;

  /// Whether users are asked for new consent at the next launch or sign-in
  /// (BRQ-01 A22).
  final bool requiresReconsent;

  /// The languages that already have a text.
  final Set<LegalLanguage> languages;
  final DateTime createdAt;
  final DateTime? announcedAt;
  final DateTime? effectiveAt;
  final DateTime? supersededAt;

  /// Whether both authoritative texts exist (BRQ-14 A3).
  bool get hasAuthoritativeTexts =>
      languages.contains(LegalLanguage.kk) &&
      languages.contains(LegalLanguage.ru);

  @override
  List<Object?> get props => [
    versionId,
    type,
    version,
    status,
    requiresReconsent,
    languages,
    createdAt,
    announcedAt,
    effectiveAt,
    supersededAt,
  ];
}

/// The text of a version in one language.
final class LegalDocumentText extends Equatable {
  const LegalDocumentText({
    required this.documentId,
    required this.language,
    required this.title,
    required this.summary,
    required this.body,
    required this.updatedAt,
  });

  final String documentId;
  final LegalLanguage language;
  final String title;

  /// The short summary of the key terms.
  final String summary;

  /// The full text, Markdown.
  final String body;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
    documentId,
    language,
    title,
    summary,
    body,
    updatedAt,
  ];
}

/// A version of a document with its texts
/// (`AdminLegalDocumentVersionResponse`).
final class LegalDocument extends Equatable {
  const LegalDocument({
    required this.version,
    required this.texts,
    this.canWrite = false,
    this.canPublishNow = false,
  });

  final LegalDocumentVersion version;
  final List<LegalDocumentText> texts;

  /// Whether the signed-in role changes legal documents (super admin and
  /// admin). Set by the use cases; the server stays the authority.
  final bool canWrite;

  /// Whether "Publish now" is offered: a draft of a type that has no
  /// effective version yet (D-25). Worked out by the use case.
  final bool canPublishNow;

  LegalDocumentText? textOf(LegalLanguage language) {
    for (final text in texts) {
      if (text.language == language) return text;
    }
    return null;
  }

  LegalDocument withAccess({
    required bool canWrite,
    required bool canPublishNow,
  }) => LegalDocument(
    version: version,
    texts: texts,
    canWrite: canWrite,
    canPublishNow: canPublishNow,
  );

  @override
  List<Object?> get props => [version, texts, canWrite, canPublishNow];
}

/// What the list of versions is narrowed by.
final class LegalVersionFilter extends Equatable {
  const LegalVersionFilter({this.type, this.status});

  static const none = LegalVersionFilter();

  final LegalDocumentType? type;
  final LegalDocumentStatus? status;

  bool get isActive => this != none;

  @override
  List<Object?> get props => [type, status];
}

/// A page of the version list.
final class LegalVersionPage extends Equatable {
  const LegalVersionPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalItems,
    this.canWrite = false,
  });

  final List<LegalDocumentVersion> items;
  final int page;
  final int totalPages;
  final int totalItems;

  /// Whether the signed-in role creates versions (super admin and admin).
  final bool canWrite;

  LegalVersionPage withCanWrite({required bool value}) => LegalVersionPage(
    items: items,
    page: page,
    totalPages: totalPages,
    totalItems: totalItems,
    canWrite: value,
  );

  @override
  List<Object?> get props => [items, page, totalPages, totalItems, canWrite];
}

/// The rules of the legal document forms (`AdminLegalDocumentText*`).
abstract final class LegalDocumentRules {
  static const pageSize = 25;
  static const titleMaxLength = 200;
  static const summaryMaxLength = 5000;
  static const bodyMaxLength = 500000;
  static const versionMaxLength = 10;

  /// `major.minor`.
  static final versionPattern = RegExp(r'^\d+\.\d+$');
}

/// The announcement of a version: when it takes effect and whether users
/// are asked for new consent.
final class LegalAnnouncement extends Equatable {
  const LegalAnnouncement({
    required this.versionId,
    required this.effectiveAt,
    required this.requiresReconsent,
  });

  final String versionId;
  final DateTime effectiveAt;
  final bool requiresReconsent;

  @override
  List<Object?> get props => [versionId, effectiveAt, requiresReconsent];
}

/// A new draft.
final class LegalVersionDraft extends Equatable {
  const LegalVersionDraft({
    required this.type,
    required this.version,
    required this.requiresReconsent,
  });

  final LegalDocumentType type;
  final String version;
  final bool requiresReconsent;

  @override
  List<Object?> get props => [type, version, requiresReconsent];
}

/// The text of a draft in one language, as typed.
final class LegalTextEdit extends Equatable {
  const LegalTextEdit({
    required this.versionId,
    required this.language,
    required this.title,
    required this.summary,
    required this.body,
  });

  final String versionId;
  final LegalLanguage language;
  final String title;
  final String summary;
  final String body;

  @override
  List<Object?> get props => [versionId, language, title, summary, body];
}
