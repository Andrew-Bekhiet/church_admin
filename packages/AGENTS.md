# packages/

Dart packages of the client, each with its own lockfile: `church_admin_annotations` and `church_admin_generator`, which it depends on by path, and `church_admin_lints`, the analyzer plugin that the root `analysis_options.shared.yaml` loads. The Dart rules in `client/AGENTS.md` apply here unchanged; run `fvm dart analyze --fatal-infos` from the package directory.

A `church_admin_lints` rule lives in its own folder under `lib/src/rules/`, is registered in `lib/src/house_rules.dart`, and gets an `// expect_lint: <rule>` case in `tool/fixtures/`. CI runs `dart run tool/check_fixtures.dart`, which fails on a missing or unexpected diagnostic and on a rule with no fixture.
