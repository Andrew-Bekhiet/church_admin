#!/usr/bin/env node
// Moves each file to the feature and layer that owns it, with its test, and points every import at the new place.
// usage: node server/firebase/functions/scripts/move_files_to_their_feature.mjs   (any cwd, after `npm ci`)
import { existsSync, globSync, mkdirSync, readFileSync, readdirSync, renameSync, rmdirSync, writeFileSync } from "node:fs";
import path from "node:path";
import ts from "typescript";

const FUNCTIONS_DIR = path.resolve(import.meta.dirname, "..");

const NEW_PLACE_OF = {
  "src/cairo_time.ts": "src/platform/pure/cairo_time.ts",
  "src/common.ts": "src/platform/callables/assert_caller.ts",
  "src/error_message_of.ts": "src/platform/pure/error_message_of.ts",
  "src/hasura/": "src/platform/hasura/",
  "src/is_same_secret.ts": "src/platform/pure/is_same_secret.ts",
  "src/secrets.ts": "src/platform/secrets.ts",
  "test/cairo_time.test.ts": "test/platform/pure/cairo_time.test.ts",
  "test/hasura/": "test/platform/hasura/",

  "src/download_app.ts": "src/app_download/get_app_download_link.ts",

  "src/auth/caller_manages_scopes.ts": "src/auth/domain/caller_manages_scopes.ts",
  "src/auth/data/canonical_email.ts": "src/auth/domain/canonical_email.ts",
  "src/auth/invitation_attempt_limiter.ts": "src/auth/data/invitation_attempt_limiter.ts",
  "src/auth/invitation_code_normalizer.ts": "src/auth/domain/invitation_code_normalizer.ts",
  "src/auth/triggers.ts": "src/auth/before_user_sign_up.ts",

  "src/export/build_export_variables.ts": "src/export/data/build_export_variables.ts",
  "src/export/export.ts": "src/export/export_data.ts",
  "src/export/row_mappers/": "src/export/domain/row_mappers/",
  "src/export/to_excel.ts": "src/export/domain/to_excel.ts",

  "src/khen_etfi/core/": "src/khen_etfi/data/",
  "test/khen_etfi/core/": "test/khen_etfi/data/",

  "src/photos/photo_table.ts": "src/photos/domain/photo_table.ts",
  "src/storage_proxy.ts": "src/photos/storage_proxy.ts",
  "src/storage_triggers.ts": "src/photos/on_photo_uploaded.ts",
  "test/storage_proxy.test.ts": "test/photos/photo_callables.test.ts",
  "test/storage_triggers.test.ts": "test/photos/on_photo_uploaded.test.ts",

  "src/push/push_target.ts": "src/push/domain/push_target.ts",
  "src/push/send_push_to_holders_of_any_permission_and_prune_unregistered.ts":
    "src/push/application/send_push_to_holders_of_any_permission_and_prune_unregistered.ts",
  "src/push/send_push_to_targets_and_prune_unregistered.ts":
    "src/push/application/send_push_to_targets_and_prune_unregistered.ts",
  "src/register_firebase_installation.ts": "src/push/register_firebase_installation.ts",
  "test/push/send_push_to_holders_of_any_permission_and_prune_unregistered.test.ts":
    "test/push/application/send_push_to_holders_of_any_permission_and_prune_unregistered.test.ts",
  "test/register_firebase_installation.test.ts": "test/push/register_firebase_installation.test.ts",

  "src/notify_screen_capture_attempt.ts": "src/screen_capture/notify_screen_capture_attempt.ts",
  "test/screen_capture/notify_permission_holders_of_screen_capture_attempt.test.ts":
    "test/screen_capture/application/notify_permission_holders_of_screen_capture_attempt.test.ts",
  "test/screen_capture/screen_capture_push.test.ts": "test/screen_capture/domain/screen_capture_push.test.ts",

  "src/notify_study_year_roll_failure.ts": "src/study_year_roll/notify_study_year_roll_failure.ts",
};

for (const file of globSync("{src,test}/**/*.ts", { cwd: FUNCTIONS_DIR }).sort()) {
  const target = newPlaceOf(file);
  const before = readFileSync(absolute(file), "utf8");
  const after = importsMoved(before, file, target);

  if (after !== before) writeFileSync(absolute(file), after);
  if (target !== file) move(file, target);
}

function newPlaceOf(file) {
  const oldPlace = Object.keys(NEW_PLACE_OF)
    .find((place) => (place.endsWith("/") ? file.startsWith(place) : file === place));

  return oldPlace ? file.replace(oldPlace, NEW_PLACE_OF[oldPlace]) : file;
}

function importsMoved(source, file, target) {
  return relativeSpecifiersOf(source).reduceRight((text, specifier) => {
    const imported = path.join(path.dirname(file), `${specifier.text}.ts`);
    const movedSpecifier = specifierFrom(target, newPlaceOf(imported));

    return target === file && newPlaceOf(imported) === imported
      ? text
      : text.slice(0, specifier.getStart() + 1) + movedSpecifier + text.slice(specifier.getEnd() - 1);
  }, source);
}

function relativeSpecifiersOf(source) {
  return ts.createSourceFile("source.ts", source, ts.ScriptTarget.Latest, true).statements
    .filter((statement) => ts.isImportDeclaration(statement) || ts.isExportDeclaration(statement))
    .flatMap((statement) => statement.moduleSpecifier ?? [])
    .filter((specifier) => specifier.text.startsWith("."));
}

function specifierFrom(importer, imported) {
  const relative = path.relative(path.dirname(importer), imported).replace(/\.ts$/, "");

  return relative.startsWith(".") ? relative : `./${relative}`;
}

function move(file, target) {
  if (existsSync(absolute(target))) throw new Error(`${target} exists already, so ${file} cannot move there`);

  mkdirSync(path.dirname(absolute(target)), { recursive: true });
  renameSync(absolute(file), absolute(target));
  removeIfEmpty(path.dirname(absolute(file)));
  console.log(`moved ${file} -> ${target}`);
}

function removeIfEmpty(directory) {
  if (readdirSync(directory).length === 0) rmdirSync(directory);
}

function absolute(file) {
  return path.join(FUNCTIONS_DIR, file);
}
