# Review guide: Cloud Functions

These rules add to the root `REVIEW.md`. The conventions themselves live in `server/firebase/functions/AGENTS.md`. Functions deploy on merge, and most of them call Hasura with the admin secret. The worst bugs found in #1–#149 were here: an account takeover through invite claims (#111, #124) and linking a person outside the caller's scope (#139).

## Structure

ESLint checks where a file goes and what it may import. Review what it cannot see:

- An entry that decides more than who may call and whether the request is well formed: that belongs in `application/` or `domain/`.
- A `platform/` file that only one feature uses: it belongs to that feature.
- A second name in `OFFERED_FEATURES` (`eslint.structure.mjs`) where moving the code would have done.

## Admin-secret calls

- Before a mutation that uses the admin secret, the function authorizes the caller for every ID the caller passed in, not only for the scopes the caller named.
- An export or query run as admin applies the caller's full scope itself, including service gender and study-year limits.

## Hasura responses

Hasura reports a GraphQL error as HTTP 200 with an `errors` key. Every request goes through `hasuraDataOrThrow` (`src/platform/hasura/hasura_data_or_throw.ts`), which throws when Hasura refuses or does not answer, so that a failed query is never read as "no row" and never falls through to an insert or a claim. A `data/` module lets that error pass: only the use case or entry above it may turn it into a fallback (`nullIfHasuraFails`). Partial `data` together with `errors` counts as a refusal.

## Account identity

Trace each change to sign-up, sign-in, invite claims, and account deletion through the whole lifecycle:

- A seeded row is claimed only when its `auth_id` is null.
- A row whose account was deleted cannot be claimed by a new sign-up for the same email.
- Re-registering after deletion works.
- Email is compared in one canonical form.
- A claim that fails partway leaves the row claimable again.
- The `uid` survives every one of these paths (see `server/hasura/AGENTS.md`).

## Errors

Distinct failures keep distinct codes the client can localise, whether an entry throws an `HttpsError` or the code below it a `Refusal`. Do not flatten them into `unknown` with an empty message.

## Values the client reads

A value written for the client keeps the client's type. For example, a sender ID must be a UUID even when the sender is the system.
