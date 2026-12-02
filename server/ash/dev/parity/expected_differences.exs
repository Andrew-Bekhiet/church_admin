# Rule 5: every difference the parity harness may report between twin A
# (master's Hasura) or the snapshot and twin B (Ash). Each entry names its
# `rule` (preservation, read, query or write), optionally `subject`, `kind`,
# `key` and `user` (missing fields match anything; `*` matches any run of
# characters), the `reason` and the Linear `issue`. See
# ChurchAdmin.Dev.Parity.Gate. The list may only shrink: a full run fails on
# an entry that explains nothing.
[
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
    kind: ["row_count_differs", "rows_differ"],
    reason:
      "A one-time migration records season 2026 as rolled by the previous system when no 2026 row exists (decision 109).",
    issue: "ENG-266"
  },
  %{
    rule: "preservation",
    subject: "operations.study_year_roll_runs",
    kind: "column_values_differ",
    key: ["id", "season_year", "status", "recorded_at", "error", "step_counts"],
    reason:
      "The season 2026 marker row above (decision 109) adds a value to every column of the snapshot.",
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
      "edits",
      "latestConfessions",
      "latestKodases",
      "persons.lastEdit"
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
    subject: "areas",
    kind: "field_extra_in_ash",
    key: ["last_edit", "last_edit_user_name", "last_visit", "last_visit_user_name"],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "attendanceRecords",
    kind: "field_extra_in_ash",
    key: ["meeting_name", "person_name", "recorded_by_user_name"],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "classMemberships",
    kind: "field_extra_in_ash",
    key: ["class_name"],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "classes",
    kind: "field_extra_in_ash",
    key: [
      "last_edit",
      "last_edit_user_name",
      "service_name",
      "study_year_from_order",
      "study_year_to_order"
    ],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "families",
    kind: "field_extra_in_ash",
    key: [
      "address_area_name",
      "address_district_name",
      "address_full_address_text",
      "address_apartment_number",
      "address_family_name",
      "address_geolocation",
      "address_house_code",
      "address_special_landmark",
      "address_store_name",
      "address_storey_number",
      "address_substreet_name",
      "data_check_address_check",
      "data_check_completeness_percent",
      "data_check_family_check",
      "data_check_is_complete",
      "address_street_name",
      "church_name",
      "last_edit",
      "last_edit_user_name",
      "last_father_visit",
      "last_father_visit_user_name",
      "last_visit",
      "last_visit_user_name"
    ],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "familyContacts",
    kind: "field_extra_in_ash",
    key: ["person_type_order"],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "familyRelations",
    kind: "field_extra_in_ash",
    key: ["child_name", "parent_name"],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "groupMemberships",
    kind: "field_extra_in_ash",
    key: ["group_name"],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "groups",
    kind: "field_extra_in_ash",
    key: ["default_meeting_name", "last_edit", "last_edit_user_name", "service_name"],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "meetings",
    kind: "field_extra_in_ash",
    key: ["group_name", "service_name", "study_year_order"],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "personHobbies",
    kind: "field_extra_in_ash",
    key: ["hobby_name"],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "personTags",
    kind: "field_extra_in_ash",
    key: ["tag_name"],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "persons",
    kind: "field_extra_in_ash",
    key: [
      "address_area_name",
      "address_district_name",
      "address_full_address_text",
      "address_apartment_number",
      "address_family_name",
      "address_geolocation",
      "address_house_code",
      "address_special_landmark",
      "address_store_name",
      "address_storey_number",
      "address_substreet_name",
      "data_check_address_check",
      "data_check_completeness_percent",
      "data_check_family_check",
      "data_check_is_complete",
      "address_street_name",
      "church_name",
      "college_name",
      "family_name",
      "father_name",
      "job_name",
      "last_attended_at",
      "last_call",
      "last_call_user_name",
      "last_confession_day",
      "last_confession_day_user_name",
      "last_edit",
      "last_edit_user_name",
      "last_kodas_day",
      "last_kodas_day_user_name",
      "last_visit_at",
      "last_visit_at_user_name",
      "main_phone",
      "person_type_order",
      "qualification_name",
      "school_name",
      "serving_church_name",
      "shammas_level_order",
      "state_name",
      "store_name",
      "study_year_order",
      "user_name"
    ],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "serviceMemberships",
    kind: "field_extra_in_ash",
    key: ["service_name"],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "serviceMembershipsAsAdmin",
    kind: "field_extra_in_ash",
    key: ["service_name"],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "services",
    kind: "field_extra_in_ash",
    key: [
      "default_meeting_name",
      "last_edit",
      "last_edit_user_name",
      "next_service_name",
      "study_year_from_order",
      "study_year_to_order"
    ],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "stores",
    kind: "field_extra_in_ash",
    key: [
      "address_area_name",
      "address_district_name",
      "address_full_address_text",
      "address_apartment_number",
      "address_family_name",
      "address_geolocation",
      "address_house_code",
      "address_special_landmark",
      "address_store_name",
      "address_storey_number",
      "address_substreet_name",
      "address_street_name",
      "admin_family_name",
      "last_edit",
      "last_edit_user_name"
    ],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "streets",
    kind: "field_extra_in_ash",
    key: ["last_edit", "last_edit_user_name", "last_visit", "last_visit_user_name"],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
    issue: "ENG-266"
  },
  %{
    rule: "read",
    subject: "users",
    kind: "field_extra_in_ash",
    key: ["last_edit", "last_edit_user_name", "person_name"],
    reason:
      "Values of related rows Ash exposes as calculations and aggregates for sorting and display; Hasura serves them through relationship objects. Rule 2 does not compare their values yet.",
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
  %{
    rule: "write",
    kind: "hasura_ignores_ash_rejects",
    reason:
      "Hasura answers a by-primary-key update or delete outside the role's permission filter with null and no error; Ash answers forbidden, or not_found when the actor cannot read the row. Neither twin changes a row (the probe checks that).",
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
    subject: ["deleteFamily", "deleteService", "deleteArea", "deleteStreet"],
    kind: ["outcome_differs", "row_only_in_hasura"],
    user: "unapproved/* +deleteData",
    reason:
      "Every raw permission gate requires approval on the branch (decision 107); master's delete filters read deleteData and writeAllData without it, so an unapproved holder soft-deleted rows.",
    issue: "ENG-266"
  },
  %{
    rule: "write",
    subject: "deleteClass",
    kind: ["outcome_differs", "row_only_in_hasura"],
    key: ["in_scope", "in_scope|*", "out_of_scope", "out_of_scope|*"],
    reason:
      "Hasura let deleteData, writeAllData or an edit grant on the class's service each delete a class on its own, approval aside; the fixed rule needs approval, deleteData and edit on the class's service (decision 107).",
    issue: "ENG-266"
  },
  %{
    rule: "write",
    subject: [
      "updatePerson",
      "updateFamily",
      "updateClass",
      "updateGroup",
      "updateStreet",
      "updateStore",
      "updatePersonSpiritData",
      "deleteGroup",
      "deleteClass"
    ],
    kind: ["outcome_differs", "row_only_in_hasura"],
    key: "out_of_scope_soft_deleted*",
    reason:
      "The target is already soft-deleted: master's update filters (and its group and class delete filters) ignore deleted_at, so Hasura renamed or re-deleted it and wrote an edit row; the branch hides archived rows and answers not_found (forbidden first when the actor also lacks deleteData). The user chose the branch's refusal for a data-check override on a soft-deleted family (fixer2 16(b)) and the same decision covers writes to soft-deleted targets.",
    issue: "ENG-266"
  },
  %{
    rule: "write",
    subject: "overrideDataCheck",
    kind: ["outcome_differs", "row_only_in_hasura"],
    key: "out_of_scope_soft_deleted*",
    reason:
      "User decision: the branch refuses a data-check override on a soft-deleted family (relation/not-found, ReferencesVisible), where master inserted one.",
    issue: "ENG-266"
  },
  %{
    rule: "write",
    subject: "deleteFamily",
    kind: ["outcome_differs", "row_only_in_hasura"],
    key: ["out_of_scope", "out_of_scope|*"],
    user: "approved/* +deleteData",
    reason:
      "User decision: writeAllData acts only with readAllData on the branch, so a writeAllData holder without readAllData cannot find a live family outside its scope and gets not_found; master's delete filter let it soft-delete the family.",
    issue: "ENG-266"
  },
  %{
    rule: "query",
    kind: "rows_differ",
    subject: [
      "Area adminUsers.user MultiSelectOperator._nin*",
      "Family children.child MultiSelectOperator._nin*",
      "Family parents.parent MultiSelectOperator._nin*",
      "Group adminUsers.user MultiSelectOperator._nin*",
      "Group meetings MultiSelectOperator._nin*",
      "Person attendanceHistory.meeting MultiSelectOperator._nin*",
      "Person attendanceHistory.person MultiSelectOperator._nin*",
      "Person attendanceHistory.recordedByUser MultiSelectOperator._nin*",
      "Person callHistory.user MultiSelectOperator._nin*",
      "Person classes.class MultiSelectOperator._nin*",
      "Person confessionHistory.user MultiSelectOperator._nin*",
      "Person editHistory.user MultiSelectOperator._nin*",
      "Person groups.group MultiSelectOperator._nin*",
      "Person hobbies.hobby MultiSelectOperator._nin*",
      "Person kodasHistory.user MultiSelectOperator._nin*",
      "Person services.service MultiSelectOperator._nin*",
      "Person tags.tag MultiSelectOperator._nin*",
      "Person visitHistory.user MultiSelectOperator._nin*",
      "Service adminUsers.user MultiSelectOperator._nin*",
      "Service classes MultiSelectOperator._nin*",
      "Service meetings MultiSelectOperator._nin*",
      "User adminOn.area MultiSelectOperator._nin*",
      "User adminOn.group MultiSelectOperator._nin*",
      "User adminOn.service MultiSelectOperator._nin*",
      "User adminOn.serviceStudyYearData MultiSelectOperator._nin*",
      "User adminOn.user MultiSelectOperator._nin*"
    ],
    reason:
      "User decision (class N, fixer2 decision 7): noneOf and doesNotContain through a to-many relationship mean no related row matches, so a parent with no related row matches; master's _nin/_nilike inside the relationship required some other related row.",
    issue: "ENG-266"
  },
  %{
    rule: "query",
    kind: "rows_differ",
    subject: [
      "Class lastEdit.user MultiSelectOperator._nin*",
      "Family address.area MultiSelectOperator._nin*",
      "Family address.district MultiSelectOperator._nin*",
      "Family address.family MultiSelectOperator._nin*",
      "Family address.fullAddressText StringOperator.doesNotContain*",
      "Family address.houseCode StringOperator.doesNotContain*",
      "Family address.specialLandmark StringOperator.doesNotContain*",
      "Family address.store MultiSelectOperator._nin*",
      "Family address.street MultiSelectOperator._nin*",
      "Family address.substreetName StringOperator.doesNotContain*",
      "Family lastEdit.user MultiSelectOperator._nin*",
      "Family lastFatherVisit.user MultiSelectOperator._nin*",
      "Family lastVisit.user MultiSelectOperator._nin*",
      "Group defaultMeeting MultiSelectOperator._nin*",
      "Meeting group MultiSelectOperator._nin*",
      "Meeting service MultiSelectOperator._nin*",
      "Meeting studyYear MultiSelectOperator._nin*",
      "Person address.area MultiSelectOperator._nin*",
      "Person address.district MultiSelectOperator._nin*",
      "Person address.family MultiSelectOperator._nin*",
      "Person address.fullAddressText StringOperator.doesNotContain*",
      "Person address.houseCode StringOperator.doesNotContain*",
      "Person address.specialLandmark StringOperator.doesNotContain*",
      "Person address.store MultiSelectOperator._nin*",
      "Person address.street MultiSelectOperator._nin*",
      "Person address.substreetName StringOperator.doesNotContain*",
      "Person college MultiSelectOperator._nin*",
      "Person family MultiSelectOperator._nin*",
      "Person job MultiSelectOperator._nin*",
      "Person lastCall.user MultiSelectOperator._nin*",
      "Person lastConfession.user MultiSelectOperator._nin*",
      "Person lastEdit.user MultiSelectOperator._nin*",
      "Person lastKodas.user MultiSelectOperator._nin*",
      "Person lastVisit.user MultiSelectOperator._nin*",
      "Person personType MultiSelectOperator._nin*",
      "Person qualification MultiSelectOperator._nin*",
      "Person school MultiSelectOperator._nin*",
      "Person servingChurch MultiSelectOperator._nin*",
      "Person shammasLevel MultiSelectOperator._nin*",
      "Person state MultiSelectOperator._nin*",
      "Person store MultiSelectOperator._nin*",
      "Person studyYear MultiSelectOperator._nin*",
      "Person user MultiSelectOperator._nin*",
      "Service defaultMeeting MultiSelectOperator._nin*",
      "Service nextService MultiSelectOperator._nin*",
      "Service studyYearFrom MultiSelectOperator._nin*",
      "Service studyYearTo MultiSelectOperator._nin*",
      "Store address.area MultiSelectOperator._nin*",
      "Store address.district MultiSelectOperator._nin*",
      "Store address.family MultiSelectOperator._nin*",
      "Store address.fullAddressText StringOperator.doesNotContain*",
      "Store address.houseCode StringOperator.doesNotContain*",
      "Store address.specialLandmark StringOperator.doesNotContain*",
      "Store address.store MultiSelectOperator._nin*",
      "Store address.street MultiSelectOperator._nin*",
      "Store address.substreetName StringOperator.doesNotContain*",
      "Store family MultiSelectOperator._nin*",
      "Store lastEdit.user MultiSelectOperator._nin*",
      "Street lastEdit.user MultiSelectOperator._nin*",
      "Street lastVisit.user MultiSelectOperator._nin*",
      "User lastEdit.user MultiSelectOperator._nin*",
      "User person MultiSelectOperator._nin*"
    ],
    reason:
      "User decision (class N, to-one half; class C): noneOf and doesNotContain through to-one relationships are NOT EXISTS of the match, so a parent whose related row is missing or unreadable matches; master's _nin/_nilike inside the relationship required the row.",
    issue: "ENG-266"
  },
  %{
    rule: "query",
    kind: "case_only_in_master",
    subject: ["Meeting audience *", "Meeting order by audience"],
    reason:
      "Meeting audience is no longer an advanced-search field on the branch: the UI could never build a filter on it (decision 101).",
    issue: "ENG-266"
  },
  %{
    rule: "query",
    kind: "rows_differ",
    subject: [
      "User adminOn.classes MultiSelectOperator.isNotEmpty",
      "User adminOn.classes MultiSelectOperator._nin",
      "Class adminUsers.user MultiSelectOperator.isNotEmpty",
      "Class adminUsers.user MultiSelectOperator._nin",
      "Class adminUsers.user PrimitiveOperator.is*Null",
      "combination or: User (User adminOn.classes MultiSelectOperator.isNotEmpty) ? (User adminOn.groupAllowRecordAttendance BooleanOperator.is$)",
      "combination or-of-not: User (User adminOn.classes MultiSelectOperator.isNotEmpty) ? (User adminOn.groupAllowRecordAttendance BooleanOperator.is$)"
    ],
    reason:
      "A grant's classes and Class.admins use the shared coverage rule (same service, grant year null or within the class's range, gender null or equal); Hasura matched start year and exact gender, so the branch finds more grant-class pairs (decisions 107-108).",
    issue: "ENG-266"
  },
  %{
    rule: "query",
    kind: "rows_differ",
    subject: [
      "Person address.* PrimitiveOperator.isNull*",
      "Person address.* StringOperator.isEmpty*",
      "Person dataCheck.* PrimitiveOperator.isNull*",
      "Family address.* PrimitiveOperator.isNull*",
      "Family address.* StringOperator.isEmpty*",
      "Store address.* PrimitiveOperator.isNull*",
      "Store address.* StringOperator.isEmpty*",
      "combination or: Store (Store address.specialLandmark PrimitiveOperator.isNull) ? (Store address.street PrimitiveOperator.isNotNull)",
      "combination or-of-not: Store (Store address.specialLandmark PrimitiveOperator.isNull) ? (Store address.street PrimitiveOperator.isNotNull)",
      "combination * Family (Family address.houseCode StringOperator.isEmpty) ? (Family address.street PrimitiveOperator.isNull)",
      "combination * Store (Store address.fullAddressText StringOperator.isEmpty) ? (Store address.specialLandmark PrimitiveOperator.isNull)",
      "combination or: Store (Store address.district MultiSelectOperator.isNotEmpty) ? (Store address.fullAddressText StringOperator.isEmpty)",
      "combination or: Person (Person address.apartmentNumber PrimitiveOperator.isNotNull) ? (Person address.specialLandmark PrimitiveOperator.isNull)"
    ],
    reason:
      "A field of a missing address or data check reads as null on the branch (a left join), so a record without one matches is-null and is-empty; Hasura's relationship filter is an EXISTS that never matches a missing row. User decision (2026-12-02, class C): keep the branch's behaviour.",
    issue: "ENG-266"
  },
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
  },
  %{
    rule: "query",
    kind: "failed_on_ash",
    subject: ["Person lastAttendance.user *", "Person order by lastAttendance.user"],
    reason:
      "Persons have no latestAttendedAt relationship on the branch yet; the branch's matrix lists it as a known backend gap.",
    issue: "ENG-292"
  }
]
