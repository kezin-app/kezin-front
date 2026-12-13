import 'dart:async';

import 'package:admin_api/admin_api.dart' show AdminApiFailure;
import 'package:admin_users/src/features/user_search/domain/analytics/user_search_events.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_by.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_page.dart';
import 'package:admin_users/src/features/user_search/domain/entities/user_search_query.dart';
import 'package:admin_users/src/features/user_search/domain/repositories/user_search_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/admin_navigation.dart';

class SearchUsersParams extends Equatable {
  const SearchUsersParams({required this.query, this.page = 1});

  final UserSearchQuery query;

  /// 1-based.
  final int page;

  @override
  List<Object?> get props => [query, page];
}

/// Searches the accounts by phone, display name, user ID or event ID
/// (BRQ-13 S3 step 1, Q-ADMIN-USERS-1). Every staff role may search; with
/// nobody signed in the search fails as unauthorized without a request.
///
/// The text is checked before any request, the way the server will:
/// 1 to 100 characters, a phone as E.164 (spaces, dashes and brackets are
/// dropped, the local `8XXXXXXXXXX` form becomes `+7XXXXXXXXXX`), a user or
/// event ID as a UUID; a refusal is
/// `SEARCH_QUERY_INVALID` (422). A phone search is access-logged by the
/// server with the masked number; nothing here logs or tracks the text. The
/// server stays the authority: a `403` comes back as a failure.
@lazySingleton
class SearchUsersUseCase extends UseCase<UserSearchPage, SearchUsersParams> {
  SearchUsersUseCase(this._repository, this._session);

  static const maxTextLength = 100;
  static const invalidCode = 'SEARCH_QUERY_INVALID';

  static final _e164 = RegExp(r'^\+[1-9]\d{7,14}$');
  static final _localPhone = RegExp(r'^8\d{10}$');
  static final _phoneChars = RegExp(r'^\+?[\d\s\-()]+$');
  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  final UserSearchRepository _repository;
  final AdminStaffSessionContract _session;

  @override
  FutureEither<UserSearchPage> call(SearchUsersParams params) async {
    final source = '$runtimeType.call';
    if (_session.currentStaff == null) {
      return Left(UnauthorizedFailure(source: source));
    }
    final query = params.query;
    final text = _normalized(query);
    if (text == _invalid) return Left(_refusal(source));
    final result = await _repository.search(
      page: params.page < 1 ? 1 : params.page,
      text: text,
      searchBy: query.searchBy,
      statuses: query.status.statuses,
    );
    final properties = {
      'search_by': query.searchBy.name,
      'has_text': text != null,
      'status_filter': query.status.name,
    };
    result.fold(
      (failure) => unawaited(
        Analytics.track(
          SearchUsersUseCaseEvent.failure(
            properties: {
              ...properties,
              AnalyticsPropertyKeys.failureType: failure.details?.type.name,
              AnalyticsPropertyKeys.failureSource: failure.source,
            },
          ),
        ),
      ),
      (page) => unawaited(
        Analytics.track(
          SearchUsersUseCaseEvent.success(
            properties: {...properties, 'items': page.items.length},
          ),
        ),
      ),
    );
    return result;
  }

  static const _invalid = '\u0000invalid';

  /// The text to send: null for no text, [_invalid] for one the server
  /// would refuse.
  static String? _normalized(UserSearchQuery query) {
    final text = query.text.trim();
    if (text.isEmpty) return null;
    if (text.length > maxTextLength) return _invalid;
    final digits = text.replaceAll(RegExp(r'[\s\-()]'), '');
    final phone = _localPhone.hasMatch(digits)
        ? '+7${digits.substring(1)}'
        : digits;
    switch (query.searchBy) {
      case UserSearchBy.phone:
        return _e164.hasMatch(phone) ? phone : _invalid;
      case UserSearchBy.userId:
      case UserSearchBy.eventId:
        return _uuid.hasMatch(text) ? text.toLowerCase() : _invalid;
      case UserSearchBy.displayName:
        return text;
      case UserSearchBy.auto:
        return _phoneChars.hasMatch(text) && _e164.hasMatch(phone)
            ? phone
            : text;
    }
  }

  static Failure _refusal(String source) => AdminApiFailure(
    source: source,
    statusCode: 422,
    errorCode: invalidCode,
    details: const FailureDetails(statusCode: 422),
  );
}
