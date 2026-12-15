# CI workflows

## Kinds of workflow

Every workflow is one of four kinds. Its `name:` is written for the Actions sidebar, not copied from the filename.

- **PR check** (`check-*.yml`): a reusable workflow that helps decide whether a PR can merge: analysis, tests, generated code, builds, the Railway plan. The **merge gate**, `pr-checks.yml`, calls them on every PR, and calls the ones that also verify `master` on every push to it. Its `changes` job maps changed paths and the event to the checks that need to run, and its `Merge gate` job fails when any check that ran failed or was cancelled. The E2E journeys run beside the gate but stay out of its `needs`: they are flaky, so a red journey is a signal to read, not a merge block. `Merge gate` is the only check branch protection should require: a check skipped by a workflow-level `paths:` filter stays Pending forever, while a skipped job counts as passed.
- **Deployment** (`deploy-*.yml`, plus `railway-config.yml`): ships what is on `master` or on a tag, and never runs on a PR. `deploy-mobile.yml` is both the store release and the Shorebird patch: a `vX.Y.Z` tag releases, a `vX.Y.Z+build` tag patches that release, and a dispatch picks the mode, so one tag never starts both. A pre-deploy check calls the same `check-*.yml` the merge gate does.
- **Dependency update** (`deps-*.yml`, plus `.github/dependabot.yml`): Dependabot's PRs and the jobs that keep them flowing, such as the issue that says a held-back toolchain major can be lifted.
- **Scheduled check** (`scheduled-*.yml`): runs on `master` on a timer and aids no merge decision, such as the twice-weekly E2E journeys.

Add a new PR check as a `check-*.yml` with `on: workflow_call`, a filter for its inputs in the `changes` job, a caller job, and that job in `Merge gate`'s `needs`. A called workflow sets no `concurrency`: `github.workflow` there is the caller's name, so its group would collide with the caller's.

**Set `working-directory` once per workflow, never per step.** A workflow that only touches `client/` sets `defaults.run.working-directory: client`; one that only touches a server project sets it to that project (`server/firebase/functions`). Every `run` step then starts there and names paths relative to it, and a step needing a subdirectory `cd`s into it inside `run`. A workflow that spans both sets no `working-directory` at all and spells every path from the repo root (`client/scripts/…`). `defaults` does not reach action inputs under `with:`, so those keep repo-root paths.

CI enforces the GraphQL halves: `client/scripts/check_graphql_schema.sh` fails when `schema.graphql` drifts from the migrations and metadata, and `client/scripts/check_generated_code.sh` fails when committed build_runner outputs differ from a fresh build (outputs of changed files on PRs, everything on master). `client/scripts/check_pigeon_code.sh` does the same for the Pigeon host APIs generated from `client/pigeons/`.

**Dependabot does not bump Hasura.** Its docker and docker-compose entries cover `server/hasura` and `server/`, but it does not read the `.cli-migrations-v3` suffix of the image tag as part of a version, so it reports the current tag as the latest. Bump `server/hasura/Dockerfile` and `server/docker-compose.yml` by hand when Hasura ships a patch.

**Pushing every layer of a stack at once starts two `pull_request` runs per head commit**, and the workflow's concurrency group cancels one. Those cancelled runs are duplicates, not failures.

## Shorebird patches

Shorebird publishes its own agent instructions and keeps them current: [agent-instructions.txt](https://docs.shorebird.dev/.well-known/agent-instructions.txt) and a [skills index](https://docs.shorebird.dev/.well-known/agent-skills/index.json) that points at the release, patch, rollback and CI scripting guides. Read those for the CLI itself. Shorebird ships no MCP server; agents use the `shorebird` CLI (`--json`, and `shorebird api` from 1.6.129). Install it with the script in [Getting started](https://docs.shorebird.dev/getting-started/) and check with `shorebird doctor`. What follows is only what this repo adds.

- Branch `patch/v<X.Y.Z>+<build>-<issue>` from the release tag. Take only the `lib/` files of the merged fix (`git checkout <merge> -- <files>`) and keep the pubspec version and `.fvmrc` as they are at the tag. Run the fix's regression tests locally without committing them. A patch branch gets no PR.
- Push a tag without a `+`, such as `v2.21.0-patch1`, then run `gh workflow run deploy-mobile.yml --ref <that tag> -f mode=patch -f version=latest`. Such a tag starts nothing on its own. The `release` environment deploys only `master` and `v*` tags, so a dispatch from a branch is rejected. A tag with a `+` (`v2.21.0+57`) starts a patch on its own with the tag name as the version, and works once per release.
- Shorebird refuses a patch (exit 70, "Not publishing") when the native side differs from the release. On Android the cause here is `posthog_flutter`, which asks for `posthog-android:[3.71.0,4.0.0)`, so Gradle picks the newest version on each build. Pin it on the patch branch to the release's version in `android/build.gradle.kts` with `allprojects { configurations.all { resolutionStrategy.force(...) } }`, and check with `android/gradlew -p android -q :app:dependencies --configuration releaseRuntimeClasspath` after `flutter build apk --config-only`.
- On iOS the cause is a build date: Firebase Database compiles `__DATE__` into `+[FIRDatabase buildVersion]`, so a patch built on a later day than the release always differs there. `deploy-mobile.yml` has no input for `--allow-native-diffs`; before passing that flag, check that the build-date string is the only difference listed.
