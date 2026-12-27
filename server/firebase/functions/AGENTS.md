# TypeScript Cloud Functions

Auth blocking functions, callables, webhooks, storage triggers, export.

## Where a file goes

`npm run lint` refuses every other place, and every import that points the other way (`eslint.structure.mjs`):

- `src/index.ts`: the setup, and the name of each deployed function.
- `src/<feature>/<deployed_function>.ts`: an **entry**. It holds the options, checks the caller, validates the request, makes one call (into `application/`, or straight into `data/` when nothing is left to decide) and answers. Only an entry knows `https` and the other triggers. A command run from `scripts/` is an entry too, and its name ends in `_command.ts`.
- `src/<feature>/application/`: the use case. It says no by throwing a `Refusal`.
- `src/<feature>/domain/`: rules and types. No Firebase, Hasura, network, settings or clock: the current time is a parameter.
- `src/<feature>/data/`: Hasura, Storage, Firebase Auth, FCM and other servers.
- `src/platform/`: what every feature stands on. `callables/` checks the caller and answers refusals, `hasura/` is the transport, `pure/` obeys the rules of a `domain/`, and `secrets.ts` lists the settings. It knows no feature.

A feature does not import another one. `push` is the exception, because other features send through it: they may import its `application/` and `domain/`. Offering a second feature means adding it to `OFFERED_FEATURES`, so ask first whether the code belongs in `platform/` or in the feature that asks.

`scripts/compare_deployed_functions.sh <commit>` shows whether a change alters what gets deployed: names, triggers, regions, options and secrets. Run it when you move or split an entry.

## Rules

- Errors: a helper returns a null/false fallback only where the caller must not learn why it failed (an account claim, an invitation code, an approval or feature-flag check). It logs with `console.error`, and the callable turns the fallback into one generic `HttpsError`. Everywhere else, throw an error with its own code the client can localise: an `HttpsError` in an entry, a `Refusal` below it, which `answeringRefusals` (`src/platform/callables/answering_refusals.ts`) answers with the same code, message and details. A fallback ends the request: no code carries on to an insert or a claim after one, because the fallback may be hiding a failed lookup.
- Hasura is reached only through `hasuraDataOrThrow` (`src/platform/hasura/hasura_data_or_throw.ts`); ESLint refuses `axios` and `hasuraServer` anywhere else, and `hasuraDataOrThrow` outside `data/`. A `data/` module throws on every failure and answers `null` or an empty list only for "nothing found". The fallback above belongs to its caller, through `nullIfHasuraFails`.
- Callables assert the caller first (`src/platform/callables/assert_caller.ts`: `assertUserAuthenticatedAndApproved`, or `assertUserEmailVerified` where approval cannot exist yet).
- Error messages should be user-friendly and localisable via error codes.
- **Keep names in sync across the client/server boundary.** A client wrapper, the callable it invokes, and the file exporting it share one name (`applyInvitationCode` / `apply_invitation_code.ts`); ESLint checks the last two. Renaming a deployed callable is a deploy-order dependency — client and functions ship separately, so a mismatched pair fails with `NOT_FOUND`.
- Functions deploy automatically on merge.
- **Tests** live in `test/` and run with Vitest against a real Hasura, not a mock: `scripts/test_against_fresh_hasura.sh` boots one from this commit's migrations and metadata, and `HASURA_SERVER=<graphql url> HASURA_ADMIN_SECRET=<secret> npm test` reuses one that is already up. Either takes a file to run alone (`npm test -- test/push`), and `npm run test:watch` reruns what a change touches. Vitest strips types without checking them, so `npm run test:types` checks them, in CI too. No other host is reachable: fake one with MSW, as `test/support/fake_khen_etfi_core.ts` does, and make a Hasura operation fail with `whileHasuraFails`. Each test seeds its own rows through `test/support/local_hasura.ts` and passes the current time in, so nothing depends on the clock or on another test's data.

The auth model (`uid` vs `auth_id`, claiming seeded users) is described in `server/hasura/AGENTS.md`; sign-up and sign-in functions must respect it.
