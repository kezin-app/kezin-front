# Client App admin app

Client App web administration panel. This app is web-only and uses a persistent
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
| `web/favicon.png` | 16 x 16 |
| `web/icons/Icon-192.png`, `web/icons/Icon-maskable-192.png` | 192 x 192 |
| `web/icons/Icon-512.png`, `web/icons/Icon-maskable-512.png` | 512 x 512 |

Each size is rendered in Figma at the target size, not scaled down from a
larger image. The maskable and the regular icon of one size are the same
full-bleed file. Do not edit the files by hand: change the component in Figma
and export again.

The tile color `#181818` (Figma variable `Schemes/Primary`) is also set as
`background_color` and `theme_color` in `web/manifest.json` and as
`theme-color` in `web/index.html`.
