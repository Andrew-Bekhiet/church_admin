# Agent guide — church_admin

Conventions for anyone (human or agent) writing code here. Rules are stated as requirements, not suggestions.

Organise files by feature or domain, not by type. A new capability that several screens use, and that later work will grow, gets its own `features/<name>/` instead of living inside the first feature that hosts it. All backend access goes through the database service module (`client/lib/src/core/services/database/`) with `graphql_codegen`-generated operations — features never issue raw GraphQL themselves.

To stream a whole collection rather than the default page size, raise the limit instead of draining pages: `dao.streamAllWithConfig(streamAllConfig: dao.baseStreamAllConfig, overrideTotalLimit: _pageSize, …)` with `static const int _pageSize` on the caller.

## Where the rest lives

Each area's rules load when you work under it. These `AGENTS.md` files win over any skill, whether it ships with the repo, a user's setup or a plugin, wherever the two disagree. The repo carries only `AGENTS.md` files, read by Claude Code 2.1.277+ (built-in `agents-md` mod, default `instructionFiles: claude-md-or-agents-md`) and Codex alike. Do not add a `CLAUDE.md` next to one: Claude Code then reads the `CLAUDE.md` and skips that directory's `AGENTS.md`.

- `client/AGENTS.md` — Dart & Flutter structure, idioms, tests, analyze/format/test commands (also binds `packages/`).
- `client/patrol_test/AGENTS.md` — E2E journeys.
- `server/hasura/AGENTS.md` — migrations and the auth model.
- `server/firebase/functions/AGENTS.md` — TypeScript Cloud Functions.
- `.github/workflows/AGENTS.md` — CI workflow conventions, and shipping a Shorebird patch.
- `.claude/skills/graphql-codegen/SKILL.md` — regenerating GraphQL code and refreshing `schema.graphql`.
- `.claude/skills/dart-testing/SKILL.md` — behaviour-first Dart tests (`/dart-testing`). `client/AGENTS.md` wins where they differ.
- `docs/agents/release-notes.md` — the three store and announcement texts every release gets.

Stacked PRs use GitHub's `gh stack` extension and its own skill, installed from the source so both stay current: `gh extension install github/gh-stack`, then `gh skill install github/gh-stack` (add `--agent claude-code --scope user` for Claude Code). Update them with `gh extension upgrade stack` and `gh skill update`.

Two more skills this repo relies on are not vendored, so they stay current with their author: [`tdd`](https://github.com/mattpocock/skills/tree/main/skills/engineering/tdd) for test-first work and [`implement`](https://github.com/mattpocock/skills/tree/main/skills/engineering/implement) for building from a spec or ticket. Install them from [mattpocock/skills](https://github.com/mattpocock/skills) (in Claude Code, the `mattpocock-skills` plugin).

## Issues and domain docs

- **Issue tracker**: issues live in Linear, team ENG, reached through [Linear's MCP server](https://linear.app/docs/mcp) (`https://mcp.linear.app/mcp`, installed in Claude Code as the `linear@claude-plugins-official` plugin). GitHub Issues are not used. See `docs/agents/issue-tracker.md`.
- **Domain glossary**: `CONTEXT.md` at the repo root names the domain concepts. Use its terms, and add a term there when you sharpen one. See `docs/agents/domain.md`.
- **Decisions**: design docs and decisions are Linear documents on their issue, not `docs/adr/`.

## Working agreements

- **Conventional commits.** `feat(scope):`, `fix(scope):`, `refactor(scope):` etc.
- **Do not write summary or README files** after implementing something unless explicitly asked.
- **Branch from the right base.** A PR branch starts from an up-to-date `origin/master` (fetch first), or from the layer below it when it belongs to a stack. Create, rebase and merge stacks with `/gh-stack`. Before `gh stack rebase`, run `git fetch origin master:master`: it rebases onto the local `master`, and a stale one replays the layers onto old history.
- **Size a PR for one review sitting:** 500–800 added lines under `lib/`, 1000 at most. When the work needs more, propose the stack layers before writing code, then stop after each layer until it is reviewed.
- **Write the PR description from `.github/pull_request_template.md`.** `gh pr create --body` and `gh pr edit --body` do not apply the template, so copy its sections yourself. A PR that adds or changes how a feature behaves fills the Review guide; every other PR deletes it.
- **Review your own diff before the first push.** Reviewers apply the `REVIEW.md` beside every changed file (root, `client/`, `server/hasura/`, `server/firebase/functions/`), and most review rounds here re-find what those files already list, above all the async and lifecycle checks in `client/REVIEW.md`. Read them, walk your diff against them, and fix what they catch before anyone else has to post it.
- **Read a file's recent history before moving or rewriting it** (`git log -5 -p -- <file>`). Refactors here have silently reverted fixes from the week before.
- **CodeRabbit reviews only on request until the repo reaches 10 stars.** After a push that is ready for review, post one `@coderabbitai review`. Its review quota is small, so post at most one request an hour, and never `full review` or `approve`. When it reports a rate limit, read the reset time from its comment rather than guessing.
- **No infrastructure identifiers in anything public.** The repo is public, so PR descriptions, commit messages, review replies and code never carry cloud project IDs or numbers, service-account emails, key IDs, workload-identity pool or provider names, or hosting project and service IDs. Workflows read them from `vars.*` and `secrets.*`. Setup commands that need them go to the maintainer privately, and the PR says "out-of-band setup (shared privately)".
- **Production holds real users' data.** Migrations are additive and preserve existing rows; never treat the schema as greenfield or propose dropping what is there.
- **Permissions hang off `auth.users_data.uid`, never `auth_id`.** Anything that changes account identity must preserve that uid; sign-up and sign-in claim a seeded row rather than inserting a second one.

## Names

These rules apply to every language and all code in the repo. A name tells the **whole truth** about its body: whenever you add or rename an identifier, read the body and make the name cover every branch it takes.

- Work that happens only sometimes says when — `maybeFormat`, `_maybeClaimPendingInvitation`, `joinValuesIfKeysDuplicated`.
- One function, one responsibility. A comparator compares a single key, and the sort composes them in order — `byRole(a, b) || byMainPhoneFirst(a, b) || byCreationDate(a, b)`.
- A class names its specific variant — `NationalPhoneDisplayFormat`.
- A function is a specific verb — `uploadUserPhotoToStorage`.
- A return value explains itself — `tryClaimInvitation()` returns whether the claim succeeded.
- A predicate's name _is_ the rule — `if (await mustVerifyEmailBeforeClaiming(authUser))`.
- A condition inside an expression gets an explaining variable — `phoneExists`, `existingPhone`.

**Keep names in sync across the client/server boundary.** A client wrapper, the callable it invokes, and the file exporting it share one name (`applyInvitationCode` / `apply_invitation_code.ts`). Renaming a deployed callable is a deploy-order dependency — client and functions ship separately, so a mismatched pair fails with `NOT_FOUND`.

## Comments — write none

Aim for **zero** comments. A comment you feel like writing is a name that is not yet telling the whole truth: rename or extract instead, following **Names**. Comments are a maintenance cost and go stale.

Doc comments are allowed only when they add value a name cannot carry. Never restate the code.

**Link the issue behind a workaround.** When code works around a bug that has a GitHub issue, the comment explaining the workaround links it as a markdown link — `[flutter/flutter#90225](https://github.com/flutter/flutter/issues/90225)`.
