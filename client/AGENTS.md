# Dart & Flutter — client/ and packages/

Loaded when working under `client/`. `packages/AGENTS.md` points here, so the same rules bind the Dart packages.

The analyzer settings are the authority. `analysis_options.shared.yaml` at the repo root holds what every Dart package shares, `analysis_options.shared_test.yaml` what their tests change, and `client/analysis_options.yaml` what the client changes. They load two analyzer plugins: solid_lints 2 and `packages/church_admin_lints`, which holds this repository's own rules. What they enable (`member_ordering`, `avoid_multiple_declarations_per_file`, `document_ignores`, `avoid_nested_cascade`, …) is enforced by the analyzer and not restated here; the message of each finding says how to fix it. A new rule of ours is tested with snippets that mark the expected finding in place (`packages/AGENTS.md`).

Generated code is exempt. `analyzer: exclude` covers `**.g.dart`, `**.freezed.dart`, `**.gql.dart`, `**.graphql.dart` and `**/__generated__/**`, and `client/build.yaml` stamps every `source_gen` output with a `// ignore_for_file: type=lint` preamble. When generated output breaks a rule that matters, fix the generator rather than the output.

## Structure

- **`layer_imports` in `client/analysis_options.yaml` says which folder may import which**, and `known_source_folders` which folders there are. A new folder comes with its rule. `except_from:` and `except:` hold real exemptions, never a way to get a change through.
- **Import the library that declares what you use.** The app has no barrels: CI fails when a library under `client/` exports another one. `fvm dart run tool/retire_barrels.dart` turns a barrel back into direct imports.
- **Move or rename files with `fvm dart run tool/move_libraries.dart <plan>`**, a file with one `old -> new` per line. It takes generated files and tests along, rewrites the imports, and stops when a line no longer fits the tree.
- **No `part`/`part of`** (`avoid_part_directives`) beyond the two exceptions below and generated code. A sealed class and its subclasses share one file while it stays under 420 lines; `avoid_multiple_declarations_per_file` allows that family, companions of 15 lines or fewer, and any `<Widget>Keys` companion (it extends `WidgetKeys`, which `analysis_options.yaml` exempts).
- **One `part` exception is the sealed `AppRoute` family**, which is too large for one file. `core/services/router/app_route.dart` is the library: it holds every import and a `part` per route, and each route stays in its feature's `presentation/navigation/` folder as a `part of` file. A part cannot import or have parts of its own, so a new route adds its imports to `app_route.dart`. A route's fields mirror its screen's constructor parameters, so callers build a route with the screen's own arguments: no wrapper extra objects. Tests cannot subclass `AppRoute`: use real routes and stub what the test router's `builder` renders.
- **The sealed `AnalyticsEvent` family is the other `part` exception.** `core/analytics/domain/models/analytics_event.dart` is the library: it holds every import and a `part` per feature event file, and each feature's events stay in its `domain/analytics/` folder as a `part of` file. Enums or types that non-analytics code uses go in the feature's `domain/models/`, not in the part file. An event serialises itself and its properties; callers hand it domain values, never a ready-made property map, and feature domain models carry no analytics keys. Keep properties coarse enough to answer a product question: no counts of individual edits, durations in days rather than milliseconds.
- **Widget keys live in a `<Widget>Keys` companion** at the end of the widget's file, and each value is a record of the class and the member's name, so no two keys can be equal. The analyzer enforces both (`widget_key_value`, `widget_keys_last`):

  ```dart
  abstract final class HomeDrawerKeys extends WidgetKeys {
    static const Key manageUsers = ValueKey((HomeDrawerKeys, #manageUsers));
    static Key destinationFor(HomeTab tab) =>
        ValueKey((HomeDrawerKeys, #destinationFor, tab));
  }
  ```

  A per-item key is a `<member>For(...)` method that appends the item's id or value to the record. A key that applies to the whole widget, on its root or passed to `super`, is named `self` (`selfFor(...)` per item); other members name the part they key. Inline identity keys that only steer reconciliation, such as `ValueKey(item.id)` on a list item, are not test keys and stay as they are; tests never rebuild them.
- **UI is mobile-first and responsive**; keep components modular and reusable rather than page-specific.
- **Never return widgets from methods** (`Widget _buildFoo()`). Extract a widget class, or if the subtree is small (under ~100 lines) inline it at the call site. Non-widget helpers returning `String`/data are fine.
- **No top-level variables or functions.** Use `static` members on the class that owns them. Inside a class that has instances, a private helper is an instance method, not a `static` one, placed below the first member that calls it.
- **Files under 350 lines.** Split before you reach the 420 that `max_file_lines` allows, by responsibility.

## Idioms

- **Pattern matching over conditionals.** `switch` on enums and sealed classes for compile-time exhaustiveness; `if (x case final y?)` for non-null matching. Use the object-pattern shorthand `Foo(:final bar?)`, not `Foo(bar: final bar?)`.
- **`package:collection`** (`maxBy`, `groupListsBy`, `mapIndexed`, `firstWhereOrNull`, `EqualitySet.from(EqualityBy(...))` for de-duplication, `.map(...).sum`, …) instead of hand-rolled folds, index loops, a cascade that replaces one element by index, and `{key: value}` map tricks. Build collections with collection `if` and `for` elements, including a conditional element for an optional entry, rather than a loop that adds to a list. Order a list with `sorted` and composed comparators, not by concatenating `where`/`whereNot` partitions.
- **Build URLs with `Uri(...)` and `queryParameters`**, never by concatenating strings and encoding by hand.
- **Let the type answer for itself.** When each member of a sealed family can answer a question on its own, make it a member of the family, not a `switch` over its subtypes somewhere else. A `switch` belongs at a consumer that decides something the types cannot know, such as which widget renders them. Values that belong to an enum value, such as a legal document's URL, live on the enum. Never add an enum that mirrors an existing sealed family; switch on the family.
- **Decode stored and server values tolerantly.** `values.firstWhereOrNull((v) => v.name == raw)`, not `byName`, so a value a newer app version or the server writes cannot crash this one.
- **A closed set of strings is an enum that owns its behaviour** (`prefer_enum_over_string_literals`). The stored or sent spelling is a field of the enum value (`wireName`), and `maybeFromWire` returns null for a name this app does not know. Code in a `data/` folder may still compare the raw string.
- **Declare a mutable local's type instead of `var`** — `List<AppRoute> resolved = stack;`.
- **Initialise fields from constructor parameters** — `required this._form`, `required super.currentUserId` — rather than through an initializer list. The SDK floor (3.14) passes a private named parameter as `form:`.
- **Domain models are classes, not record typedefs.** Behaviour (display names, formatting) belongs on the class. A record that only groups a few values inside one file is fine; give a long record type a private typedef rather than repeating it inline.
- **Take a service as a constructor parameter; a widget reads its provider through `ref`.** `avoid_service_locator` reports a static `I` getter, `globalProviderContainer` and `ProviderScope.containerOf`. Its settings in `client/analysis_options.yaml` name the few files that need the container, each with its reason. Compose services in their provider, with `ref.watch`.
- **Read through `ref` before you leave the widget.** `ref.read` throws once its widget is gone, so read the service into a local before the first `await`, before opening a dialog, sheet or route whose builder uses it, and before handing out a callback that may outlive the widget.
- **No provider for a plain Dart type** such as `Provider<List<AnalyticsBackend>>`. Build the list where it is consumed.
- **A helper with one caller is inlined at that caller as an expression.** When it needs a name, make it a private method on the class. Never declare a nested (local) function.
- **`Row.spacing` / `Column.spacing`** instead of `SizedBox` gaps; `MainAxisAlignment.space*` instead of `Expanded` where it fits; `Padding` instead of `SizedBox` in linear layouts.
- **Shape APIs over numeric approximations.** `EdgeInsetsDirectional.only(start:, end:)`, not `fromSTEB`; a bare `const Divider()` over one with hand-set colour and height — the theme owns those.
- **Bind an indexed element to a local** (`final user = users[index];`) before using it more than once.
- **Blank line between `switch` cases that each have their own body.** Stacked case labels that fall through to one shared body stay together with no blank line between them.
- **A null that should not happen gets a safe fallback first.** Rule it out with a type or a pattern when that is small; otherwise skip the element, return early, or show the plain default: `AuthBloc.I.currentUserData?.canEditObject(area) ?? false`. Throw only where a default would be worse than an error, because it would save or show wrong data, weaken sign-in or encryption, or hide a failed server operation: `await storage.read(key: name) ?? (throw StateError('Secure storage lost the $name entry'))`. A save or delete that cannot happen throws an `Exception`, not an `Error`, because the edit screens catch only `Exception` and show it.
- **Return early** rather than nesting in `else`; in loops, `continue` early instead of wrapping the rest of the body in a condition.
- **`close_sinks` does not catch a missing `dispose()`,** only an incomplete one. A `BehaviorSubject` field on a `State` with no `dispose` at all is invisible to it, so check by hand.
- **Handle errors thoroughly** with typed Dart exceptions, and carry user-facing messages as error codes so they can be localised later.
- **Presentation talks only to blocs/cubits and `application/` advanced_forms form controllers, never to repositories or data sources.** `AnalyticsService` and `LoggingService` are the exceptions: presentation may call them directly.
- **Read the advanced_forms skill before writing or reviewing a form controller.** It ships inside the package, so read the installed version's copy at `package-root:advanced_forms/skills/advanced-forms-build-forms/SKILL.md` (dart MCP `read_package_uris`) rather than vendoring it here; the web copy is [advanced-forms.leancode.co/docs/agent-skill](https://advanced-forms.leancode.co/docs/agent-skill). It covers server-side checks with `AsyncValidation` instead of a hand-written `validate()` override, and keeping `setError` for errors pushed in from outside.
- **A form copies every field it registers** (`copy_every_form_field`). The method that returns what the form edits names each field and section itself, so a forgotten one is reported. Its name is in `copying_methods` in `analysis_options.yaml`; add the name of a new one there.
- **Only classes under a feature's `presentation/screens/` read a bloc or cubit** (`context.read`/`watch`, `BlocBuilder`, …). A view that renders one state of a screen lives in `screens/` and reads the screen's cubit directly. Everything under `presentation/widgets/` takes values and callbacks, never streams, controllers or cubits: the screen computes what a widget shows (for example whether every shown item is selected) and passes it down with the callbacks. This holds for buttons with actions too.
- **A dialog returns the domain value its caller acts on** (the enum the caller switches on), not a `bool` or a string the caller has to map back.
- **Keep the upstream message** when mapping a Firebase error to a typed exception. The code drives the UI's wording; the original message is what explains the real cause.
- **A data class carries the resolved value, not a mode flag plus its inputs.** `UserAdminSubgroup(title:)`, with the caller computing the title once, not `UserAdminSubgroup(splitByStudyYear:, studyYear:)` with a derived `title` getter.
- **Name a callback for what it does** (`_loadNextPage`), not for the event that fires it (`_onUsersPageArrived`). Pass a tear-off (`onModeSelected: cubit.openFirstTabOf`) instead of a lambda that only forwards its argument.
- **No assignment inside another expression**, such as a list element. The analyzer reports only arguments.
- **A queryable field's `FieldMetadata.name` is stored data.** Users' saved sort and second-line preferences and notification queries hold it as JSON, so renaming a field's Dart name silently drops what they saved. Give the backend's name through `@QueryableField(graphqlName:)` and leave `name` alone, or migrate the stored JSON in the same change.
- **rxdart `share()` and `shareValue()` never reconnect after their last listener leaves.** `refCount` cancels the source and closes the subject at zero listeners, so a later listener gets the replayed value and then done. `switchMap` cancels the old inner stream before it listens to the new one, so a shared stream inside a `switchMap` mapper hits zero on every switch. `publishValue()` with an explicit `connect()` stays alive but replays the latest error to each new listener. Before sharing a stream across `switchMap` inners, write one test that pushes a later value after a switch and one that pushes an error; a request-count test alone passes on a frozen stream. `SharedCountSubscription` is the working example.
- **Doc comments hold only what a name cannot say** (root `AGENTS.md`, Comments). `doc_comment_on_private_member` refuses one on a private member: improve the name, or keep the reason as a plain `//` comment.

## Texts

- **Every text a user reads lives in its feature's `l10n/<feature>_ar_EG.i18n.yaml`**, and those of `core/` and `app/` in `core/l10n/`. `avoid_arabic_literals` refuses Arabic in a string anywhere else in `lib/`; `allowed:` in `analysis_options.yaml` holds the letters and names that code compares with and the quotations of the home page. `fvm dart run slang` generates `Translations` from the files; CI fails when its output is stale or nothing uses a text.
- **A widget reads `Translations.of(context)`**, once at the top of `build` when it needs more than one text: `final texts = Translations.of(context).localAuth;`. Code without a context (a service, a cubit, an enum, a callback that runs in its own isolate) reads the global `t`.
- **Give a parameter its type**, `${name: String}`. A number is passed as a number, `${count: wholeNumber}`, and the message writes it in Arabic digits: the caller never formats it, and `int` and `double`, which print Western digits, are not used. `wholeNumber` rounds; a value that can have decimals is a `decimalNumber`. Both are defined in `@@types` of `core_ar_EG.i18n.yaml`. A date or a time is passed formatted, as a `String`.
- **The search reads the name of a `@QueryableField` from `<feature>.<class>Fields.<field>`**, and the one of a `@Queryable` from `….title`. Without the text the generated code does not compile. `label:` is for a field only code uses.
- **A domain model holds a value, presentation turns it into text.** The texts of an enum's values are one entry, `rule(context=DataCheckRule, param=rule):`, with the enum imported in `slang.yaml`, and a widget asks `texts.dataChecks.rule(rule: rule)`: a value without a text does not compile. For a sealed family write an extension in the feature's `presentation/utils/`, such as `violation.messageIn(texts)`.
- **Tests write the expected Arabic out**, so a changed text fails a test. Reading it through `t` would compare the text with itself. An app that a test builds sits in a `TranslationProvider`, as in `main.dart`.

## Where helpers go

- `presentation/screens/` holds screens and the views that render one of a screen's states. `presentation/widgets/` holds widget classes and their Keys companions only. Extensions go in `utils/`; result and model classes go in `domain/models/`.
- One consumer → private member in that file. Multiple consumers → the feature's `utils/`. A model's own display behaviour → a method on the model.
- **A helper that works on a Dart type is an extension on that type** (`json.nonNullPairs` on `Map`), not a static method on a holder class. When you add one, fold in the copies the files you touch already carry.
- **File size is not a reason to extract.** A helper of 20 source lines or fewer with a single consumer stays a private instance method on that consumer, even when the file then passes 350 lines. The 420 ceiling still binds. Pulling a helper out to satisfy a line limit also pushes you to pass state in as parameters, which turns a live read into a snapshot taken at the wrong moment.

## Tests

Unit tests are a **design tool**, not a bug-finding tool. Integration and manual testing catch regressions.

- **Assert observable behaviour, never interactions.** Check the state the unit ends in, not which collaborators it called. The one exception is an outgoing command at the system edge, such as launching a URL or a write the server receives: that command *is* the behaviour, so verify it with a mocktail `Mock` and `verify(...)` rather than a hand-written fake that records calls. Assert what the command means (the parsed `Uri` and its `queryParameters`), not its byte-level encoding. The exception covers the command, not the steps around it: a retry or state-machine test asserts the state it ends in. It also does not license counting: leave out `.called(n)` unless how many times is itself the behaviour (a second tap must not open a second chat), and never verify every call an SDK wrapper makes. `avoid_verify_only_tests` reports a test that only verifies calls; the classes at the edge are listed in `analysis_options.yaml`.
- **If there is no observable difference, there is no test.** Delete it rather than asserting an interaction.
- **One behaviour per test.** Don't bundle unrelated assertions.
- **Name tests as behaviour sentences** — `'selecting an existing person makes the user take that person's name'`, not `existingPerson_selectPerson_nameFollowsThePerson`. Say what is observed, never which method ran.
- **Expect the injected value, not a repeated literal** — `expect(user.name, fixture.name)`. A value the test does not own comes from the product code that owns it: a default template rendered with `renderFor`, a placeholder token from `MessageTemplate.tokenOf(field)`. Write an expected value out by hand only for the logic under test, and in one test that deliberately pins a persisted format. Seeding follows the same rule: key a fake's data on the test's own objects (`nile.id`), never a repeated id string such as `'nile'`.
- **Hand the unit its fakes; read the rest from the container the test set up.** `initGlobalProviderContainer(overrides)` returns that container. Widgets under test get it from `MaterialUiTestApp` or `TestProviderScope`.
- **Find widgets by key, never by text, tooltip or icon** (`avoid_finders_by_content`). Use the widget's own `<Widget>Keys` members, including its `<member>For(...)` methods; a widget a test needs to find gets a Keys companion in its file. What the user reads is still asserted, on the widget the key found: `expect(tester.textIn(find.byKey(SettingsScreenKeys.savedMessage)), 'تم حفظ التغييرات')`. `ShownTexts` in `test/src/shown_texts.dart` also reads the label, the error and the input of a field.
- **Mock all external services** (DB, network, filesystem). Tests must not depend on ordering or live infra.
- **Tests do not depend on the clock or the host timezone.** Use fixed dates, UTC for wire-format fixtures, and `withClock(Clock.fixed(…))` around code that asks for the time; such code reads `clock.now()`. Cairo's DST changes have broken local-time tests twice. An E2E journey that needs the backend's real date asks `E2eClock`.
- **Render the real widgets.** A harness that swaps screens for placeholder text makes the test pin the harness; assert on the real screen, or on the router's route stack.
- **No test-only switches in production code.** If a test needs a flag to pass, change the test or the design.
- **New mocks use `mocktail`.** Tests still on `mockito` migrate when touched: stub every member the mockito nice mock answered by default, and `registerFallbackValue` for custom argument types.
- **Drive the path production takes.** Simulate app lifecycle through `WidgetsBindingObserver` under `fakeAsync` instead of calling internals such as `LocalAuthService.scheduleReauth()`.
- **After changing a shared widget or model** (`ViewableObjectList`, `ViewableObjectWidget`, form fields, anything under `core/`), run the full test bundle, not only the tests you touched: every screen that uses it changed too.
- **Verify red before trusting green.** Break the line under test by editing it, confirm a meaningful failure, then edit it back. Never park the fix in `git stash`: the stash is shared with every worktree, and an interrupted session leaves the fix there. A bug fix's regression test must fail on the unfixed code.
- Don't unit-test wiring, DI registration, or configuration — that belongs in integration tests.
- Beyond unit tests: standard **widget tests** for Flutter UI, and **integration tests per API module**. E2E journeys: see `client/patrol_test/AGENTS.md`.

These rules win over any skill (`/dart-testing` in `.claude/skills/dart-testing/`, or [`tdd`](https://github.com/mattpocock/skills/tree/main/skills/engineering/tdd)) that allows call-count assertions or prefers a real database.

## Analyze, format, test

Every Dart and Flutter command goes through `fvm` (the repo pins Flutter in `.fvmrc`), from `client/`.

```sh
cd client
fvm dart analyze --fatal-infos
```

No path argument: a directory argument such as `lib` silently drops every solid_lints and church_admin_lints diagnostic while core diagnostics still show, so the run looks clean; a single file path keeps them. `--plugins` is a no-op. Keep `--fatal-infos`: most solid_lints diagnostics are `info`, so a plain run exits 0 with findings outstanding. CI runs the same command in `check-client.yml`.

In a fresh checkout or worktree, run `fvm flutter pub get` before the first `dart format`. Without resolved packages the formatter cannot read `analysis_options.yaml`, prints an easily missed "Failed to resolve package URI" warning, drops the repo's formatter settings and rewrites about 330 files. Stage explicit paths, never `git add -A`.

**Run `fvm dart format lib test patrol_test pigeons tool` from `client/` before committing**, covering every tracked Dart directory, not only the directory you touched. `dart format .` also walks the untracked `build/` directory and reports about 68 files as changed while git stays clean. The repo has mixed line endings per file; formatting a single subdirectory is how mixed endings have survived review. CI fails on unformatted code (`dart format --set-exit-if-changed .` in `check-client.yml`, which prints the diff).

**Tests**: run the suite through the test bundle, which compiles it once and is much faster than `fvm flutter test` on a list of files; see [flutter/flutter#90225](https://github.com/flutter/flutter/issues/90225). Two calls from `client/`, because the sandbox breaks `fvm` inside `$(…)`: `scripts/generate_test_bundle.sh` rewrites `test/test_bundle.dart` and prints the few files it could not bundle; then run `fvm flutter test --dart-define CI=true test/test_bundle.dart <printed files>`. Filter to a feature with `--plain-name` or `--name` on the bundle rather than listing test files.

After editing a Pigeon definition under `pigeons/`, run `scripts/regenerate_pigeon.sh`, which regenerates the Dart and Swift output and formats it.

GraphQL codegen has its own sequence and gotchas: use the `graphql-codegen` skill (`.claude/skills/graphql-codegen/SKILL.md`).

## Screenshots for a UI pull request

A PR that changes visible UI links screenshots of the new UI in its description. Generate them with a throwaway widget test and delete the test afterwards; it never joins the suite.

- Load Cairo, El Messiri and Amiri from `client/assets/fonts/`, plus the MaterialIcons and `material_symbols_icons` fonts, with `FontLoader`. Without them Arabic text and icons render as boxes.
- Use `ThemingService.getDefault`, RTL, and a 1170x2532 view at 3x. Set `WidgetsApp.debugAllowBannerOverride = false` to drop the debug banner.
- Capture with `matchesGoldenFile` and `--update-goldens` into a temporary directory outside the repo.
- Host the PNGs on an orphan branch named `<branch>-screenshots` and reference each by commit SHA as `blob/<sha>/<file>?raw=true`, so the link survives later pushes.
- Keep the description's prose under about 100 lines. The template's Review guide (diagram and tables) does not count towards that.
