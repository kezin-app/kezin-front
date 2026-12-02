# client_safety

Client reports, blocks and appeals module.

The package follows `docs/architecture/feature-module-structure.md`.
Localization and generated module assets are available internally through
`context.l10n` and `context.assets`. Internal context, assets, constants,
endpoints, and navigation paths must not be exported from the package barrel.
