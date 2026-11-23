# Workspace Structure

```text
workspace/
├── apps/
│   ├── client_app/
│   ├── admin_app/
│   └── widgetbook/
│
├── modules/
│   ├── core/
│   ├── design_system/
│   ├── shared/
│   ├── client_auth/
│   ├── admin_auth/
│   └── ...
│
└── packages/
    ├── project_lints/
    ├── native_logger/
    ├── code_generators/
    └── ...
```

## apps/

Runnable applications.

Contains application composition, entry points, environment configuration, dependency injection setup, and feature integration.

`apps/widgetbook` (package `kezin_widgetbook`) is the web-only Widgetbook catalogue of the design system. It depends on `design_system` only, has no localization, and shows the palette, type scale, spacing, shape and elevation tokens and the icon set in the light and the dark theme; the size, state and motion tokens have no page yet. The spacing page is tested against the design system's own list (`KezinSpacing.values`) and the Icons page is built from `KezinIcons.values`; the other pages are hand-maintained lists. Each component story registers its use case in `apps/widgetbook/lib/src/kezin_widgetbook.dart`.

## modules/

Business and platform modules.

Contains reusable application modules such as `core`, `design_system`, `shared`, and feature modules. Icons live in `design_system`: SVG exports of the Figma `Shared/Icon/*` components under `assets/icons/kezin/`, rendered with `KezinIcon(KezinIcons.x)`; Material `Icons` are not used. Modules implement business logic and UI, and can be shared across multiple applications.

The module dependencies you can watch on 

## packages/

Technical libraries and developer tooling.

Contains reusable packages that are independent of the product domain, such as custom lints, code generators, plugins, utilities, and developer tools.