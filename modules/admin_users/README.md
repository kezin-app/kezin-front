# admin_users

## Responsibility

Owns the `users` section of the Web Admin (BRQ-13 S3): finding a user by phone, display name, user ID or event ID. The profile, data requests, legal holds, the commercial badge and staff accounts come with the later stories of Epic 203.

## Features

- `user_search`: the users list with its search, the search-type choice and the status filter panel (Story 203.1).

## Public API

- localization delegate and DI package module;
- module router (`adminUsersShellRoute`, `adminUsersRoutes`) and generated route classes.

## External DI dependencies

- `AdminApi` (the generated `/v1/admin` client from `admin_api`) once the real data source is registered;
- `AdminStaffSessionContract` from `shared` (the signed-in staff member).

## Routes

- `/home/users` for the list.

## Endpoints

`admin_users_list_users`. The users backend does not exist yet: `FakeUserSearchRemoteDataSource` serves the data source (seeded accounts, last four digits of the phone only); `UserSearchRemoteDataSourceImpl` is the generated-client implementation to register when the backend exists.

## Assets

Module assets belong under `assets/admin_users/` and are exposed internally through `context.assets`.

## Localization

English, Kazakh, and Russian ARB files generate `AdminUsersLocalizations`; module widgets use `context.l10n`.

## Forbidden dependencies

The module must not depend on `admin_app`, another feature module, or another package's `src/` tree.
