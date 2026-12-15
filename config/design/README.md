# Design tokens

`Light.tokens.json` and `Dark.tokens.json` are Figma's variable export (Material 3
collection, one file per mode). Only these two modes are stored; the other modes
of the export (contrast levels and color themes) are not used.

The `Schemes` group holds the 51 colors of the design-system palette (the 49
Material roles plus `Brand` and `On Brand`). `State Layers`, `Extended Colors`
and `Add-ons` are not read.

The files are source data and are not edited by hand: re-export from Figma and
replace them. Nothing reads them yet.
