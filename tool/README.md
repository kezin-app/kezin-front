# Repository tools

Repository automation is split by responsibility:

- `scripts/` contains Bash scripts that only orchestrate commands
  sequentially.
- `validation/` contains Dart validation tools.
- `generation/` contains Dart tools that create or transform repository files.

Use `snake_case` for both shell and Dart filenames.

`validation/run_changed_tests.dart` runs tests only in changed testable
packages. Pass the comparison revision with `--base <git-revision>`.

`generation/apply_config.dart` (`make config`) writes every native file that
holds a brand value from `config/brand/brand.<flavor>.json`, and nothing else:

- `config/brand/client/<flavor>/app_identity.xcconfig` per flavor (app name,
  bundle id and the iOS-only keys; the reversed Google client id comes from
  `GOOGLE_IOS_CLIENT_ID` of `config/env/client/config.<flavor>.json`, and a
  missing env file gives a placeholder under the brand organization);
- the iOS permission texts (`Info.plist`, `InfoPlist.strings` in en, ru, kk);
- the deep-link hosts (Android manifest, iOS entitlements);
- the admin web files (`index.html`, `manifest.json`, rounded icons and
  favicon, derived from the maskable icons named in the brand file).

It is idempotent: a second run changes nothing, and a PNG counts as current
when its pixels match. `--check` writes nothing, lists the stale files and
exits 1; CI runs it and run and build targets of the `Makefile` warn on it.
It fails when a brand key and an `Env` key share a name, when the brand files
hold different keys, or when a native file lost the line it patches. Its
parts live in `generation/src/`; a later step adds its own part (color
palette, fonts) to the list in `apply_config.dart`. The generated files are
never edited by hand.

`make check` runs `apply_config.dart --check` and every validator below.

`scripts/run_all_tests.sh` and `validation/run_changed_tests.dart` pass the
development brand file to every `flutter test` (`BRAND_FILE=<path>` and
`--brand-file <path>` pick another one).

Every script has a test in `test/tool/`.

`validation/check_arb_completeness.dart` (run by `make check`) fails when a
package with an `l10n.yaml` lacks an en, ru or kk ARB file, when ru or kk lacks
a key of the English template (or has an extra one), or when a message uses a
word banned by project rule 4 («проверено», «безопасно», "checked" and their
forms). The release build and deploy targets in the `Makefile` run `make check`
first.
