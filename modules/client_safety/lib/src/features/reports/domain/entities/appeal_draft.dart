import 'package:equatable/equatable.dart';
import 'package:shared/shared.dart';

/// An appeal (BRQ-11 S2 step 3, S4 step 2): [subjectId] is the case, the
/// moderation action or the automated decision, as [subject] says. The text
/// is optional context, 20-1 000 characters when given.
class AppealDraft extends Equatable {
  const AppealDraft({
    required this.subject,
    required this.subjectId,
    required this.idempotencyKey,
    this.description,
  });

  final AppealSubject subject;
  final String subjectId;
  final String idempotencyKey;
  final String? description;

  @override
  List<Object?> get props => [subject, subjectId, idempotencyKey, description];
}
