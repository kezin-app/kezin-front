# Kezin Widgetbook

Catalogue of the Kezin design system, browsable in the light and the dark
theme. It shows five token groups today - palette, type scale, spacing, shape
and elevation (with the focus indicator) - and the icon set; the size, state
and motion tokens have no page. Component stories add their use cases one by one. A developer tool, not
product UI: web only, English labels, no localization.

The package is named `kezin_widgetbook` because a package cannot carry the
name of its `widgetbook` dependency.

## Run

From the repository root:

```sh
make widgetbook
```

or from this directory:

```sh
flutter run -d chrome
flutter build web
```

The theme switch (Light / Dark) is the **Theme** addon on the **Addons** tab
of the right panel. It renders the use case under `KezinTheme.light()` or
`KezinTheme.dark()`.

## Structure

- `lib/src/kezin_widgetbook.dart` - the `Widgetbook` root: theme addon and the
  directory tree, written by hand (no `widgetbook_generator`).
- `lib/src/foundations/` - Palette, Type scale, Spacing, Shape, Elevation.
  Each page lists its tokens explicitly with their Figma names.
  `icons_page.dart` (Icons) is built from `KezinIcons.values` instead: a new
  icon shows up without touching the page.
- `test/` - widget tests against values typed by hand from the token mapping.
  Only the spacing page is compared with the design system's own list
  (`KezinSpacing.values`), so only a new spacing fails a test by itself. The
  Icons page is itself built from `KezinIcons.values`; its test checks one
  tile per value and that a glyph loads and paints from this package, not
  the icon list (that is the design system's own test). The other counts (51 / 30 / 10 / 6) compare a hand-typed page list with a
  hand-typed test list: a reminder to update the page with the token, not a
  guard.

## Rules

- Depends on `design_system` only (plus `widgetbook`, `material_ui`;
  `flutter_svg` in tests, to inspect the rendered icons).
- Icons are `KezinIcon(KezinIcons.x)`; no Material `Icons.*`.
- Read theme values through `context.kezin*` and the static Kezin token
  classes; no hex, `Colors.`, `Theme.of(` or `fromSeed`. Check with
  `dart run tool/validation/check_design_tokens.dart --root apps/widgetbook`
  from the repository root (no `--root` scans the whole workspace).
- `widgetbook` imports `package:flutter/material.dart`, whose `ThemeData` is
  a different type from the `material_ui` one. Keep `Widgetbook(appBuilder:)`
  with a `material_ui` `MaterialApp` and the generic `ThemeAddon<ThemeData>`;
  `Widgetbook.material` and `MaterialThemeAddon` do not accept `KezinTheme`.
- Every component story registers its use cases here: add one
  `WidgetbookComponent` to `_directories()` in `kezin_widgetbook.dart`.
