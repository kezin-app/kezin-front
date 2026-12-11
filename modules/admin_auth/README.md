# admin_auth

## Responsibility

Owns staff sign-in with e-mail and password (BRQ-13 R11, A16; D-32, no
code or MFA step), setting a password from a setup link, and the staff
session, with their localization, DI and routes.

## Features

- `sign_in`: the sign-in form, its error messages (wrong credentials,
  lockout with `blocked_until`, disabled, suspended, rate limited) and the
  reason the server ended the last session.
- `password_setup`: sets the password from the one-time link a staff member
  receives (BRQ-13 4.3).
- `staff_session`: restores the session when the app starts, renews it once
  after a `401`, signs out, and reports when the server ended it (idle or
  revoked).

Every data source calls the backend through `admin_api`. The seeded fakes
for tests are in the dev-only package `packages/admin_test_support`.

## Public API

- localization delegate;
- DI package module;
- `adminAuthRoutes` and generated route classes;
- `StaffSessionBloc` and `StaffSessionEndReason`;
- `StaffMember`: its `role` is `AdminStaffRole` of `shared`, and
  `toCurrentStaff()` gives the `AdminCurrentStaff` other modules see.

The module also registers the implementations of `AdminStaffSessionContract`
(`shared`), which other admin modules read, and of `StaffSessionRenewal`
(`admin_api`).

## External DI dependencies

- `AdminApi`, `AdminAuthRefreshClient` and `StaffAccessTokenStore` from
  `admin_api`.

## Routes

- `sign-in`: the sign-in form;
- `sign-in/password-setup?token=…`: the password setup form.

The backend's link is `/setup-password?token=…`; `web/index.html` of
`admin_app` turns it into the hash route.

## Session storage

The access token is kept in memory only, in `StaffAccessTokenStore`; the
refresh token is the httpOnly cookie `kezin_staff_refresh`, which the app
never reads or stores (D-8). After a reload the app asks for a new access
token with that cookie, so the staff member stays signed in while the
session is valid.

## Assets

Module assets belong under `assets/admin_auth/` and are available internally through `context.assets`.

## Localization

English, Kazakh, and Russian ARB files generate `AdminAuthLocalizations`; module widgets use `context.l10n`.

## Forbidden dependencies

The module must not depend on `admin_app`, another feature module, or another package's `src/` tree.
