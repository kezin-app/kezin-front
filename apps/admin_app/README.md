# Kezin admin app

Kezin web administration panel. This app is web-only and uses a persistent
sidebar with nested URL navigation.

Run from this directory:

```sh
flutter run -d chrome --dart-define-from-file=config/config.development.json
```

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
