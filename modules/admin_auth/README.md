# admin_auth

## Responsibility

Owns staff sign-in with e-mail and password (BRQ-13 R11, A16; D-32, no
code or MFA step) and the interim in-memory staff session, with their
localization, DI and routes.

## Features

- `sign_in`: the sign-in form, error-code mapping (wrong credentials,
  lockout with `blocked_until`, disabled, suspended, rate limited) and
  opening the in-memory session.
- `session`: interim session state (`SessionBloc`) read from the in-memory
  store; replaced by `staff_session` (refresh, idle sign-out, server
  sign-out) in story 201.4.

Until the staff auth backend exists, `FakeSignInRemoteDataSource` serves
`SignInRemoteDataSource` with seeded accounts (see its doc comment);
`SignInRemoteDataSourceImpl` on the generated `admin_api` client replaces
it by one DI annotation.

## Public API

- localization delegate;
- DI package module;
- `adminAuthRoutes` and generated route classes;
- `SessionBloc`, `StaffMember` (its `role` is `AdminStaffRole` of `shared`).

## External DI dependencies

- `AdminApi` and `StaffAccessTokenStore` from `admin_api`;
- analytics services from `core`.

## Routes

- `sign-in` with the sign-in form as its only child.

## Session storage

The access token is kept in memory only, in `StaffAccessTokenStore`; the
refresh token is the httpOnly cookie `kezin_staff_refresh`, which the app
never reads or stores (D-8). A reload starts signed out until 201.4.

## Assets

Module assets belong under `assets/admin_auth/` and are available internally through `context.assets`.

## Localization

English, Kazakh, and Russian ARB files generate `AdminAuthLocalizations`; module widgets use `context.l10n`.

## Forbidden dependencies

The module must not depend on `admin_app`, another feature module, or another package's `src/` tree.
