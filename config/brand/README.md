# Brand configuration: client app identity

Everything that identifies the client app on a device lives here, one folder
per flavor under `config/brand/client/`: the app name, the bundle id /
application id, the launcher icon and the splash screen. The files are committed and are the only source of
these values for local builds, Xcode and CI. They hold no secrets.

```text
config/brand/client/
├── development/
│   ├── app_identity.xcconfig        # app name, bundle id, icon set, launch screen
│   ├── flutter_launcher_icons.yaml  # flutter_launcher_icons config
│   ├── flutter_native_splash.yaml   # flutter_native_splash config
│   └── images/
│       ├── icon.png
│       ├── icon_foreground.png
│       └── icon_monochrome.png
└── production/                      # same files
```

## App name and bundle id

`<flavor>/app_identity.xcconfig`:

```text
APP_DISPLAY_NAME = Kezin
PRODUCT_BUNDLE_IDENTIFIER = app.kezin.mobile
ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon-production
LAUNCH_SCREEN_STORYBOARD = LaunchScreenProduction
```

The name is the same in every app language (ru, kk, en).

The file is read directly, with no generation step:

| Reader | How |
| --- | --- |
| iOS (`flutter build`, Xcode Run, Fastlane) | `#include` in `ios/Flutter/{Debug,Release,Profile}-<flavor>.xcconfig`; the plain `Debug` and `Release` configurations include the production file. |
| Android | `android/app/build.gradle.kts` loads it with `java.util.Properties` (UTF-8) and sets `applicationId` and the `appName` manifest placeholder (`android:label`) per flavor. |
| Fastlane | `ios/fastlane` and `android/fastlane` (`helpers.rb`, `Appfile`) read `PRODUCT_BUNDLE_IDENTIFIER`. |

Dart code does not read this file. Use `package_info_plus` to read the name or
bundle id at runtime.

Format rules, because Xcode, Gradle and Fastlane all parse the file:

- only `KEY = value` lines;
- no comments, no quotes, no `$(...)` references, no backslashes;
- UTF-8.

A bundle id cannot change after the first App Store or Google Play upload.

## Sign in with Apple and Google

The same file carries two iOS-only keys (Story 101.4):

| Key | Value |
| --- | --- |
| `CODE_SIGN_ENTITLEMENTS` | `Runner/Runner.entitlements`, which enables Sign in with Apple. |
| `GOOGLE_REVERSED_CLIENT_ID` | The reversed iOS OAuth client id of the flavor (`com.googleusercontent.apps.…`), registered as a URL scheme in `ios/Runner/Info.plist` for the Google sign-in callback. It defaults to the placeholder `app.kezin.google.unconfigured`, because an empty URL scheme fails App Store validation. |

The client ids themselves are the optional `GOOGLE_IOS_CLIENT_ID` and
`GOOGLE_SERVER_CLIENT_ID` of `config/env/client/config.<flavor>.json`. Without the id a
platform needs (iOS: the iOS client id, Android: the server client id), the
"Continue with Google" button is hidden and SMS sign-in stays.

The reversed id and the iOS client id are two forms of one value: set
`GOOGLE_REVERSED_CLIENT_ID` in the xcconfig together with
`GOOGLE_IOS_CLIENT_ID` in the config of the same flavor, never one alone.

### Setup steps

1. Sign in with Apple: in the Apple developer account enable the Sign in
   with Apple capability on **both** App IDs, `app.kezin.mobile` and
   `app.kezin.mobile.development`. The entitlements file is already wired
   through `CODE_SIGN_ENTITLEMENTS`.
2. Google Cloud Console, one project, OAuth consent screen configured, then
   create these OAuth clients:
   - **iOS** per flavor (bundle ids above). Its client id goes to
     `GOOGLE_IOS_CLIENT_ID` of `config/env/client/config.<flavor>.json`; its reversed
     form (`com.googleusercontent.apps.<id>`) goes to
     `GOOGLE_REVERSED_CLIENT_ID` of `config/brand/client/<flavor>/app_identity.xcconfig`.
   - **Android** per flavor: package name from the app identity and the
     SHA-1 fingerprint of the signing key (debug keystore for local runs,
     the upload and Play app-signing keys for releases, once per flavor).
     Android clients have no key in the app; Google matches package and
     SHA-1.
   - **Web (server)**: its client id goes to `GOOGLE_SERVER_CLIENT_ID` of
     the config. Android requires it, and the backend verifies the ID
     token against the client ids it is configured with.
3. Give the backend the same client ids (`GOOGLE_IOS_CLIENT_ID`,
   `GOOGLE_ANDROID_CLIENT_ID`, `GOOGLE_WEB_CLIENT_ID`) and `APPLE_BUNDLE_ID`
   of the flavor; without them it answers `PROVIDER_UNAVAILABLE`.

## Launcher icon

`images/icon.png` and `images/icon_foreground.png` come from the Figma
component set `Brand/AppIcon` (file `7l2e5xOni22SaMrFMbhnQ5`, page
`00 — Foundations`, section `07 · App Icon`, node `61982:65`). Never retouch
the artwork here: change the component in Figma and export again.

| File | Figma variant (node) | Format |
| --- | --- | --- |
| `production/images/icon.png` | `Client / Production` (`61982:44`) | 1024 x 1024, opaque, no alpha channel |
| `development/images/icon.png` | `Client / Development` (`61982:49`) | 1024 x 1024, opaque, no alpha channel |
| `production/images/icon_foreground.png` | `Client / Production` without the tile background | 1024 x 1024, transparent |
| `development/images/icon_foreground.png` | `Client / Development` without the tile background | 1024 x 1024, transparent |
| `production/images/icon_monochrome.png`, `development/images/icon_monochrome.png` | `Pin body` minus `Hole` of `Client / Production` (`61990:157`, `61990:158`), white, no tile | 1024 x 1024, transparent |

The admin web icons come from the third variant, `Admin` (`61982:56`); see
`apps/admin_app/README.md`.

Export from Figma at 1024 x 1024 in the `Light` mode of the `M3` variable
collection:

- `icon.png`: export of the variant. Figma always writes RGBA and iOS sources
  must have no alpha channel, so re-encode the file from RGBA to RGB. This
  drops the alpha channel only (every alpha value is 255); no pixel changes.
- `icon_foreground.png`: export of a temporary copy of the variant with the
  tile background hidden. Delete the copy after the export; the component set
  itself is not changed. Store the file exactly as exported.

- `icon_monochrome.png`: export of a temporary frame holding copies of the
  `Pin body` and `Hole` layers, combined with a Subtract boolean and filled
  white, with no tile. Delete the frame after the export. The pin shape is
  the same in both flavors, so both folders hold the same file.

`icon.png` is the source of the iOS icons and of the legacy Android icons.
`icon_foreground.png` is the foreground layer of the Android adaptive icon. Its
background layer is a plain color: `#5726D2` (Figma variable `Schemes/Brand`)
for production, `#FFFFFF` (`Schemes/On Brand`) for development. The
development icon is the production icon inverted: white tile, purple pin,
white hole.

`icon_monochrome.png` is the monochrome layer of the Android adaptive icon,
which Android 13 and later tint for themed icons; only its alpha is used. On
iOS 18 and later it is also the tinted icon (`image_path_ios_tinted_grayscale`),
and `icon_foreground.png` is the dark icon (`image_path_ios_dark_transparent`):
the pin on the system dark background, its hole keeping the tile color of the
flavor. With dark and tinted variants, `flutter_launcher_icons` writes the
single-size `universal` icon set (Xcode 14 and later) instead of the legacy
per-size set.

The foreground is the full tile, not a pre-padded adaptive canvas:
`flutter_launcher_icons` 0.14.4 wraps the adaptive foreground in a 16 % inset.
Do not add padding to the foreground image. The pin stays inside the central
66 % of the canvas, so Android launcher masks do not crop it.

The tile color lives in two places that must change together, because the
hole of the pin is baked into the foreground image:

| Flavor | `adaptive_icon_background` in `flutter_launcher_icons.yaml` | Hole fill in `icon_foreground.png` |
| --- | --- | --- |
| production | `#5726D2` (`Schemes/Brand`) | `#5726D2` |
| development | `#FFFFFF` (`Schemes/On Brand`) | `#FFFFFF` |

## Splash screen

`<flavor>/flutter_native_splash.yaml` configures `flutter_native_splash`. It
currently shows the icon foreground on the tile color of the flavor, for both
the classic splash and the Android 12+ splash.

iOS picks the storyboard through `LAUNCH_SCREEN_STORYBOARD`
(`UILaunchStoryboardName` in `Info.plist`). `LaunchScreenDevelopment` and
`LaunchScreenProduction` are already part of the Runner target; a new flavor
needs its storyboard added to the target in Xcode once.

## Commands

Run from the `app/` folder:

| Command | What it does |
| --- | --- |
| `make client-identity` | `client-icons` and `client-splash` |
| `make client-icons` | Runs `flutter_launcher_icons` through fvm for every flavor. The package only finds configs named `flutter_launcher_icons-<flavor>.yaml` in the app folder, so they are copied there for the run and removed afterwards. The package also rewrites `ios/Runner.xcodeproj/project.pbxproj`; the icon set name already comes from `app_identity.xcconfig`, so the target restores the project file after the run. |
| `make client-splash` | Runs, through fvm, `flutter_native_splash:create --path=../../config/brand/client/<flavor>/flutter_native_splash.yaml --flavor=<flavor>` for every flavor. |
| `make client-xcode-dev`, `make client-xcode-prod` | `flutter build ios --config-only` for the flavor, so a build started from Xcode gets the matching Dart defines. Run it again after switching the flavor in Xcode. |

Changing the name or bundle id needs no command: build again. Changing an icon
or splash image or config needs `make client-identity`; commit the generated
files.

`flutter_launcher_icons` does not touch the fallback icons, which are copies of
the production icons. Copy them again after regenerating the production icon:

- `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-<size>.png` from
  `AppIcon-production.appiconset/AppIcon-production-<size>.png`; the sizes
  the universal set no longer has (`@1x` of 20, 29, 40 and 76) are resized
  from `AppIcon-production-1024x1024@1x.png`;
- `android/app/src/main/res/mipmap-<density>/ic_launcher.png` from
  `android/app/src/production/res/mipmap-<density>/ic_launcher.png`.

## Adding a flavor

1. Copy a flavor folder and change its values.
2. Add the Gradle flavor in `android/app/build.gradle.kts`.
3. Add the Xcode build configurations and scheme with
   `ios/Flutter/{Debug,Release,Profile}-<flavor>.xcconfig` including the new
   identity file.
4. Add the flavor to `CLIENT_FLAVORS` in the `Makefile` and to `FLAVORS` in
   both Fastlane `helpers.rb` files, then run `make client-identity`.
