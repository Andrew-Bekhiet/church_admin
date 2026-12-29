# packages/

Dart packages of the client, each with its own lockfile: `church_admin_annotations` and `church_admin_generator`, which it depends on by path, and `church_admin_lints`, the analyzer plugin that the root `analysis_options.shared.yaml` loads. The Dart rules in `client/AGENTS.md` apply here unchanged; run `fvm dart analyze --fatal-infos` from the package directory.

A `church_admin_lints` rule lives in its own folder under `lib/src/rules/`, is registered in `lib/src/house_rules.dart`, and gets a test in `test/` that extends `HouseRuleTestBase`:

```dart
Future<void> test_cascadeAsPropertyTarget() => assertDiagnosticsInRanges('''
$_box
List<int> f() => ([!Box()..lock()!]).items;
''');
```

- The snippet marks the range that the rule reports: `[!…!]`, or `/*[0*/…/*0]*/`, `/*[1*/…/*1]*/` for several. `assertDiagnosticsInRangesOfFile` does the same for a file at another path, and `assertNoDiagnostics` takes code that the rule accepts.
- Assert each message of a rule in one test (`messageContainsAll`), not in every test.
- A new rule needs nothing in `test/fixture_package/`. `test/plugin_integration_test.dart` runs the real `dart analyze` on that package once, to prove that the plugin loads and follows a package's settings.

CI runs these tests in the `package-tests` job of `check-client.yml`.
