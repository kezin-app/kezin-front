import 'package:client_feed/src/common/feed_mode/domain/entities/feed_mode.dart';

/// The key of the cached first page of the feed (BRQ-03 A3), shared by the
/// feed, which writes it, and by the feed mode, which drops a user's page
/// when the order changes. It ends with the guest's city id, or `default`
/// for a user and a guest without a chosen city, then the guest's [mode], or
/// `server` for a user whose mode the server keeps. It carries no user id.
String feedFirstPageCacheKey({String? cityId, FeedMode? mode}) =>
    'feed_first_page_${cityId ?? 'default'}_${mode?.wireValue ?? 'server'}';
