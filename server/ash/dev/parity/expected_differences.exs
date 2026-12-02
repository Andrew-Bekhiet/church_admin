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
  },

  # Rule 2, read parity. `user` is "<approved|unapproved>/<user type>:<uid>".
  %{
    rule: "read",
    user: "unapproved/*",
    kind: ["missing_in_ash", "count_differs"],
    subject: [
      "areas",
      "areaStreets",
      "streets",
      "districts",
      "services",
      "activityDays",
      "studyYears",
      "churches",
      "fathers",
      "schools",
      "colleges",
      "universities",
      "jobs",
      "qualifications",
      "hobbies",
      "tags",
      "personStates",
      "personTypes",
      "shammasLevels"
    ],
    reason:
      "Maintainer's answer of 2026-10-20: unapproved users read nothing except their own person data; Hasura let them read places, services and lookups (decision 110).",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    user: "unapproved/human:*",
    kind: ["extra_in_ash", "count_differs"],
    subject: [
      "persons",
      "contacts",
      "familyContacts",
      "mainContacts",
      "confessions",
      "kodases",
      "edits"
    ],
    reason:
      "An unapproved user reads their own person and the rows hung off it; Hasura hid their own person until approval (decision 110).",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    user: "approved/*",
    kind: "missing_in_ash",
    subject: [
      "contacts",
      "familyContacts",
      "mainContacts",
      "serviceMemberships",
      "groupMemberships",
      "classMemberships"
    ],
    reason:
      "Maintainer's answer: an archived (soft-deleted) person's memberships and contacts are hidden from every actor; Hasura showed them (decision 111). Seed check: every missing row hangs off a deleted person.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "scopeGrants.classes",
    kind: "extra_in_ash",
    reason:
      "A grant's class list uses the shared class-coverage rule (same service, null year or gender = any) and shows what the grant can read, as the maintainer chose (option b); Hasura matched start year and exact gender (decisions 107-108).",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "users",
    kind: ["flag_differs", "field_missing_in_ash"],
    reason:
      "Catch-up port pending (lane accounts): automated accounts are read-only and userType is not served yet (decision 189).",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "meetings",
    kind: "field_missing_in_ash",
    key: "auto*",
    reason:
      "Catch-up port pending (lane fingerprint): the auto attendance and communion windows on meetings are not served yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "persons",
    kind: "field_missing_in_ash",
    key: "nationalId",
    reason: "persons.national_id is removed by the maintainer's decision (decision 54).",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "studyYears",
    kind: "field_missing_in_ash",
    key: "id",
    reason:
      "Ash serves the primary key order as the study year's id; the generated text id column is private (decision 37).",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    kind: "field_extra_in_ash",
    key: [
      "*_name",
      "*_order",
      "last_*",
      "address_*",
      "main_phone",
      "address_full_address_text"
    ],
    reason:
      "Ash exposes values of related rows as calculations and aggregates for sorting and display (Hasura serves them through relationship objects); rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "attendanceRecords",
    kind: "field_extra_in_ash",
    key: "time",
    reason: "`time` is a calculation repeating `datetime`, which Hasura serves too.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "serviceMemberships",
    kind: "field_extra_in_ash",
    key: "is_outside_service_study_years",
    reason:
      "The computed field became an Ash calculation readable with the membership (decision 61); Hasura served it to its admin role only. Exposes nothing beyond the membership and the service the user already reads.",
    issue: "ENG-266"
  },

  # Rule 4, write parity. `key` is "<in_scope|out_of_scope|none>[|<table>|<row key>]".
  %{
    rule: "write",
    kind: "hasura_ignores_ash_rejects",
    reason:
      "Hasura answers a by-primary-key update or delete outside the role's permission filter with null and no error; Ash answers Forbidden. Neither twin changes a row (the probe checks that).",
    issue: "ENG-266"
  },
  %{
    rule: "write",
    subject: ["overrideDataCheck", "clearDataCheckOverride"],
    reason:
      "Catch-up port pending (lane accounts): master requires changeDataChecks on data check overrides and dropped the own-family branch.",
    issue: "ENG-266"
  },
  %{
    rule: "write",
    kind: "row_only_in_hasura",
    key: "*|auth.users_permissions_by_entity_id_cache|*",
    reason:
      "Hasura's triggers keep the permission cache table in sync on every write; Ash dropped the table for per-request scopes (decision 28).",
    issue: "ENG-266"
  },
  %{
    rule: "write",
    subject: "deleteClass",
    kind: ["outcome_differs", "row_only_in_hasura"],
    reason:
      "Hasura let bare deleteData or writeAllData delete any class; the fixed rule needs approval, deleteData and edit on the class's service (decision 107).",
    issue: "ENG-266"
  },

  # Rule 3, query parity. `subject` is the case description.
  %{
    rule: "query",
    kind: "failed_on_hasura",
    subject: [
      "*Person lastAttendance*",
      "*Person order by lastAttendance*",
      "*Area lastVisit*",
      "*Area order by lastVisit*"
    ],
    reason:
      "Master's Hasura has no persons lastAttendance or areas lastVisit relationship; master's own matrix skips these (AdvancedQueryKnownBackendGaps on a46870a66).",
    issue: "ENG-292"
  }
]
