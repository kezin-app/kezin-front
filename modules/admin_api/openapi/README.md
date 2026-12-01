# Admin API contract

`openapi.yaml` is a verbatim copy of the Kezin API contract:

- Source: `kezin-app/kezin-project`,
  `_bmad-output/planning-artifacts/architecture/architecture-Kezin-2026-11-23/contracts/openapi.yaml`
- Commit: `356d3519a94e2918b05dac86bcb1dd8c6c703aad` (last change of the contract file; adds `incident_registered` and `audit_chain_mismatch` to `AdminStaffAlertType`)

Never edit the copy by hand; replace it with a newer version of the source
file and regenerate.

## Regenerate

From `modules/admin_api`:

```sh
fvm dart run tool/generate.dart          # writes lib/gen/api
fvm dart run tool/generate.dart --check  # fails when lib/gen/api is out of date
```

`tool/generate.dart` writes a copy of the contract without the
`unevaluatedProperties: false` lines (swagger_parser 2.4.0 cannot read them)
to `.dart_tool/admin_api/openapi.yaml` and runs swagger_parser with
`swagger_parser.yaml`: Dio client, plain DTOs (no build_runner), only the
`/v1/admin/**` paths, unused models pruned, `ErrorResponse` kept. Commit the
whole `lib/gen/api` output; never edit it by hand.
