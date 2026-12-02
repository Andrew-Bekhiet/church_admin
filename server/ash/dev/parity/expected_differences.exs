# Rule 5: every difference the parity harness may report between twin A
# (master's Hasura) or the snapshot and twin B (Ash). Each entry names its
# `rule` (preservation, read, query or write), optionally `subject`, `kind`,
# `key` and `user` (missing fields match anything; `*` matches any run of
# characters), the `reason` and the Linear `issue`. See
# ChurchAdmin.Dev.Parity.Gate. The list may only shrink: a full run fails on
# an entry that explains nothing.
[
  # Rule 1, data preserved.
  %{
    rule: "preservation",
    subject: "auth.users_permissions_by_entity_id_cache",
    kind: "table_dropped",
    reason:
      "The permission cache is replaced by per-request actor scopes (decision 28); its rows are derived from grants, which are kept.",
    issue: "ENG-266"
  },
  %{
    rule: "preservation",
    subject: "public.persons",
    kind: "column_dropped",
    key: "national_id",
    reason: "persons.national_id is removed by the maintainer's decision (decision 54).",
    issue: "ENG-266"
  },
  %{
    rule: "preservation",
    subject: "operations.study_year_roll_runs",
    kind: "column_added",
    key: "notified_at",
    reason: "The study-year failure alert records when it notified (decision 19).",
    issue: "ENG-266"
  },
  %{
    rule: "preservation",
    subject: "operations.study_year_roll_runs",
    kind: "row_count_differs",
    reason:
      "A one-time migration records season 2026 as rolled by the previous system when no 2026 row exists (decision 109); an added row changes every column checksum too.",
    issue: "ENG-266"
  },
  %{
    rule: "preservation",
    subject: "operations.study_year_roll_runs",
    kind: "column_values_differ",
    reason: "Follows from the season 2026 marker row above (decision 109).",
    issue: "ENG-266"
  },
  %{
    rule: "preservation",
    subject: "public.ash_schema_migrations",
    kind: "table_added",
    reason: "Ecto's migration table (decision 4); adoption fills it with the Hasura versions.",
    issue: "ENG-266"
  },
  %{
    rule: "preservation",
    subject: "public.oban_*",
    kind: "table_added",
    reason: "Oban's job tables replace pg_cron and Hasura event triggers (decisions 18-19).",
    issue: "ENG-266"
  }
]
