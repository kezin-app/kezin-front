# Kezin admin app

Kezin web administration panel. This app is web-only and uses a persistent
sidebar with nested URL navigation.

## Run against a backend

`config/config.<flavor>.json` is git-ignored; copy `config/config.example.json`
and set `API_URL` (the API host, no path: the client adds `/v1/admin`):

```sh
cp config/config.example.json config/config.development.json
# local stack of a kezin-back checkout: API_URL is http://localhost:<api port>
# from `make stack-info` there (the default stack uses 8000).
flutter run -d chrome --web-port 5173 --dart-define-from-file=config/config.development.json
```

- Use `--web-port 5173`: the backend allows the origin `http://localhost:5173`
  (`CORS_ALLOWED_ORIGINS` in `config/run/config.development.env`) and the staff
  refresh cookie only travels when the backend sends
  `Access-Control-Allow-Credentials`, so set `CORS_ALLOW_CREDENTIALS=true` in
  the backend's development env for local work (never commit that).
- The first staff account of a stack: `make create-super-admin EMAIL=<address>`
  in the backend checkout prints a one-time setup link; open
  the link (`<ADMIN_APP_BASE_URL>/setup-password?token=...`) to set the password in the app; `web/index.html` turns it into the hash route.

### Real backend or fakes

Every admin data source that has a `/v1/admin` endpoint on the backend calls
it through the generated `admin_api` client; the place form's cities, districts,
categories and address search and the analytics category filter read the
public `/v1/catalogs/*` and `/v1/geo/search` with the same Dio. The few
without a usable endpoint (web push token registration, assignable staff, see
`_bmad-output/implementation-artifacts/config-todos.md`, A5) always run on
their seeded fakes. `USE_FAKE_BACKEND=true` (in the config file or as
`--dart-define=USE_FAKE_BACKEND=true`) keeps the fakes for every module, for
offline work and demos; the demo staff accounts are listed in
`FakeSignInRemoteDataSource`. Widget and unit tests start the module
containers with `AdminBackend.fakeEnvironment`. A module is wired by giving the
real data source `@LazySingleton(as: X, env: [AdminBackend.realEnvironment])`
and the fake `env: [AdminBackend.fakeEnvironment]` (lazy: an eager singleton
breaks the web app at start-up).

Build the production website:

```sh
flutter build web --dart-define-from-file=config/config.production.json
```

## Web icons

`web/favicon.png` and the four files in `web/icons/` are exports of the `Admin`
variant of the Figma component set `Brand/AppIcon` (file
`7l2e5xOni22SaMrFMbhnQ5`, section `07 · App Icon`, node `61982:56`), in the
`Light` mode of the `M3` variable collection.

| File | Size |
| --- | --- |
| `web/favicon.png` | 32 x 32 |
| `web/icons/Icon-192.png`, `web/icons/Icon-maskable-192.png` | 192 x 192 |
| `web/icons/Icon-512.png`, `web/icons/Icon-maskable-512.png` | 512 x 512 |

The maskable files are the full-bleed Figma exports. `web/icons/Icon-192.png`,
`Icon-512.png` and `web/favicon.png` are the same exports with rounded corners
(22 % radius, transparent outside; the favicon is scaled down to 32 px),
made by `python3 tool/round_web_icons.py web`. Do not edit the files by hand:
change the component in Figma, export the maskable files again and re-run the
script (or export the rounded variant at 32, 192 and 512 px from Figma).

The tile color `#181818` (Figma variable `Schemes/Primary`) is also set as
`background_color` and `theme_color` in `web/manifest.json` and as
`theme-color` in `web/index.html`.
