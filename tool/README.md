# Repository tools

Repository automation is split by responsibility:

- `scripts/` contains Bash scripts that only orchestrate commands
  sequentially.
- `validation/` contains Dart validation tools.
- `generation/` contains Dart tools that create or transform repository files.

Use `snake_case` for both shell and Dart filenames.

`validation/run_changed_tests.dart` runs tests only in changed testable
packages. Pass the comparison revision with `--base <git-revision>`.

`validation/check_arb_completeness.dart` (`make check-l10n`) fails when a
package with an `l10n.yaml` lacks an en, ru or kk ARB file, when ru or kk lacks
a key of the English template (or has an extra one), or when a message uses a
word banned by project rule 4 («проверено», «безопасно», "checked" and their
forms). The release build and deploy targets in the `Makefile` run it first.
