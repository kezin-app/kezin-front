# Admin app

Web administration panel. This app is web-only and uses a persistent
sidebar with nested URL navigation.

## Run against a backend

`config/env/admin/config.<flavor>.json` is git-ignored; copy `config/env/admin/config.example.json`
and set `API_URL` (the API host, no path: the client adds `/v1/admin`):

```sh
cp config/env/admin/config.example.json config/env/admin/config.development.json
# local stack of a backend checkout: API_URL is http://localhost:<api port>
# from `make stack-info` there (the default stack uses 8000).
flutter run -d chrome --web-port 5173 \
  --dart-define-from-file=../../config/env/admin/config.development.json \
  --dart-define-from-file=../../config/brand/brand.development.json
```

- Use `--web-port 5173`: the backend allows the origin `http://localhost:5173`
  (`CORS_ALLOWED_ORIGINS` in `config/run/config.development.env`) and the staff
  refresh cookie only travels when the backend sends
  `Access-Control-Allow-Credentials`, so set `CORS_ALLOW_CREDENTIALS=true` in
  the backend's development env for local work (never commit that).
- The first staff account of a stack: `make create-super-admin EMAIL=<address>`
  in the backend checkout prints a one-time setup link; open
  the link (`<ADMIN_APP_BASE_URL>/setup-password?token=...`) to set the password in the app; `web/index.html` turns it into the hash route.

### Backend

Every admin data source calls the backend: the `/v1/admin` operations through
the generated `admin_api` client, and the place form's cities, districts,
categories and address search and the analytics category filter through the
public `/v1/catalogs/*` and `/v1/geo/search` on the same Dio. The app has no
fake or offline mode. The seeded fakes live in the dev-only
`packages/admin_test_support` package; widget and unit tests register them by
hand over the module containers (see `test/support/shell_harness.dart`).
Register real data sources lazily (`@LazySingleton(as: X)`): an eager
singleton breaks the web app at start-up.

Build the production website:

```sh
flutter build web \
  --dart-define-from-file=../../config/env/admin/config.production.json \
  --dart-define-from-file=../../config/brand/brand.production.json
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

The maskable files are the full-bleed Figma exports; their sources live in
`config/brand/admin/` and `make config` copies them here byte for byte. `web/icons/Icon-192.png`,
`Icon-512.png` and `web/favicon.png` are the same exports with rounded corners
(22 % radius, transparent outside; the favicon is scaled down to 32 px),
written by `make config` (`tool/generation/apply_config.dart`) from the two
maskable files named in the brand file (`BRAND_ADMIN_ICON_MASKABLE_192` and
`BRAND_ADMIN_ICON_MASKABLE_512`). Do not edit the five generated files by hand:
change the component in Figma, export the maskable sources in
`config/brand/admin/` again and run
`make config`. `web/index.html` and `web/manifest.json` also take the admin
name from the brand file and are patched in place by the same command.

The tile color `#181818` (Figma variable `Schemes/Primary`) is also set as
`background_color` and `theme_color` in `web/manifest.json` and as
`theme-color` in `web/index.html`.
