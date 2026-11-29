# Shipping a Shorebird patch

A patch replaces the Dart code of a version that is already in the stores. It cannot change native code.

## Build the patch branch

- Branch `patch/v<X.Y.Z>+<build>-<issue>` from the release tag.
- Take only the `lib/` files of the merged fix: `git checkout <merge> -- <files>`. Keep the pubspec version and `.fvmrc` as they are at the tag.
- Run the fix's regression tests locally without committing them. A patch branch gets no PR.

## Trigger it

- Push a tag without a `+`, such as `v2.21.0-patch1`, then run `gh workflow run patch.yml --ref <that tag> -f base_version=latest`.
- The `release` environment deploys only `master` and `v*` tags, so a dispatch from a branch is rejected.
- A tag with a `+` (`v2.21.0+57`) starts Patch on its own with the tag name as the version, and works once per release.
- Every new `v*` tag also starts Release. Its `validate-tag` job accepts only `X.Y.Z`, so it fails and `release-mobile` is skipped. Nothing is published, and that red run is expected.

## When Shorebird refuses the patch

Shorebird stops with exit 70 and "Not publishing" when the native side differs from the release.

- **Android: a floating native dependency.** `posthog_flutter` asks for `posthog-android:[3.71.0,4.0.0)`, so Gradle picks the newest version in that range on each build and the DEX differs. On the patch branch, pin it to the release's version in `android/build.gradle.kts` with `allprojects { configurations.all { resolutionStrategy.force(...) } }`. Check with `android/gradlew -p android -q :app:dependencies --configuration releaseRuntimeClasspath` after `flutter build apk --config-only`. Gradle dependency locking on master would remove the need.
- **iOS: a build date.** Firebase Database compiles `__DATE__` into `+[FIRDatabase buildVersion]`, so a patch built on a later day than the release always differs there. `patch.yml` has no input for `--allow-native-diffs`. Before passing that flag, check that the build-date string is the only difference in the list.
- iOS plugin dependencies do not drift: the committed `Package.resolved` in `Runner.xcworkspace` pins them.
