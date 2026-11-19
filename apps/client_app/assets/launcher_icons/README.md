# Client launcher icon sources

The images in this folder come from the Figma component set `Brand/AppIcon`
(file `7l2e5xOni22SaMrFMbhnQ5`, page `00 — Foundations`, section
`07 · App Icon`, node `61982:65`). Never retouch the artwork here: to change
the icon, change the component in Figma and repeat the export steps below.

| File | Figma variant (node) | Format |
| --- | --- | --- |
| `production.png` | `Client / Production` (`61982:44`) | 1024 x 1024, opaque, no alpha channel |
| `development.png` | `Client / Development` (`61982:49`) | 1024 x 1024, opaque, no alpha channel |
| `production_foreground.png` | `Client / Production` without the tile background | 1024 x 1024, transparent |
| `development_foreground.png` | `Client / Development` without the tile background | 1024 x 1024, transparent |

The admin web icons come from the third variant, `Admin` (`61982:56`); see
`apps/admin_app/README.md`.

## How the files are produced

Export from Figma at 1024 x 1024 in the `Light` mode of the `M3` variable
collection.

- `<flavor>.png` — export of the variant. Figma always writes RGBA, and iOS
  sources must have no alpha channel, so the file is re-encoded from RGBA to
  RGB. This drops the alpha channel only (every alpha value is 255); no pixel
  color changes.
- `<flavor>_foreground.png` — export of a temporary copy of the variant with
  the tile background hidden. The copy is deleted after the export; the
  component set itself is not changed. The file is stored exactly as exported.

## How the files are used

`<flavor>.png` is the source of the iOS icons and of the legacy Android icons.
`<flavor>_foreground.png` is the foreground layer of the Android adaptive icon;
its background layer is a plain color: `#5726D2` (Figma variable
`Schemes/Brand`) for production, `#FFFFFF` (`Schemes/On Brand`) for
development.

The development icon is the production icon inverted: white tile, purple pin,
white hole. That is the only difference between the flavors. On a white
background the development tile has no visible edge.

The foreground is the full tile, not a pre-padded adaptive canvas:
`flutter_launcher_icons` 0.14.4 wraps the adaptive foreground in a 16 % inset,
which puts the tile into the launcher viewport at the same proportion as the
plain icon. Do not add padding to the foreground image.

The pin stays inside the central 66 % of the canvas, so Android launcher masks
do not crop it.

In each flavor the tile color lives in two places that must change together,
because the hole of the pin is baked into the foreground image and has to match
the background layer:

| Flavor | `adaptive_icon_background` in `flutter_launcher_icons-<flavor>.yaml` | Hole fill in `<flavor>_foreground.png` |
| --- | --- | --- |
| production | `#5726D2` (`Schemes/Brand`) | `#5726D2` |
| development | `#FFFFFF` (`Schemes/On Brand`) | `#FFFFFF` |

The brand color `#5726D2` is also the pin itself in
`development_foreground.png`.

## Generating the icons

From the repository root, generate both Android and iOS flavor icons with:

```bash
make client-icons
```

Generated Android resources are written under each flavor's `android/app/src/`
directory. Generated iOS catalogs are written under `ios/Runner/Assets.xcassets`
and selected by the matching Xcode build configuration.

The generator also rewrites `ios/Runner.xcodeproj/project.pbxproj`: it only
removes the quotes around the existing `AppIcon-<flavor>` values. Revert that
change (`git checkout -- ios/Runner.xcodeproj/project.pbxproj`).

The generator does not touch the fallback icons. They are copies of the
production icons and must be copied again after every regeneration:

- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-<size>.png` — copy of
  `AppIcon-production.appiconset/AppIcon-production-<size>.png`;
- `android/app/src/main/res/mipmap-<density>/ic_launcher.png` — copy of
  `android/app/src/production/res/mipmap-<density>/ic_launcher.png`.
