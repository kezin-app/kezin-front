/// What a search text is matched against (`search_by` of
/// `admin_users_list_users`; BRQ-13 S3 step 1, Q-ADMIN-USERS-1). `auto`
/// lets the server pick by the shape of the text.
enum UserSearchBy { auto, phone, displayName, userId, eventId }
