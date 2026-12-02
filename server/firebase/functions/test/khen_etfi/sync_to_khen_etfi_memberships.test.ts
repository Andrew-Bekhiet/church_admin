import assert from "node:assert/strict";
import { after, afterEach, before, beforeEach, describe, it, mock } from "node:test";
import {
  ensureStudyYearsAndPersonTypesExist,
  runSql,
  seedClass,
  seedGroup,
  seedServiceForYears,
  softDeleteRow,
  tableRowOf,
} from "../support/local_hasura";
import {
  addPersonToGroup,
  addPersonToService,
  rowWhere,
  seedPersonInFamily,
} from "../support/khen_etfi_seeds";
import {
  HasuraEventFixture,
  KhenEtfiTestEnvironment,
  hasuraEventOf,
  postToSyncToKhenEtfi,
  startKhenEtfiTestEnvironment,
} from "../support/khen_etfi_webhook";

const ADDED_AT = "2026-11-21T09:00:00.123456";
const CHANGED_AT = "2026-11-22T10:30:00.654321";
const ADDED_UPDATED_AT = "2026-11-21T09:00:00.123Z";
const CHANGED_UPDATED_AT = "2026-11-22T10:30:00.654Z";

function membershipPath(cohortRef: string, personId: string): string {
  return `/v1/integration/assignments/m:${cohortRef}:${personId}`;
}

function membershipOf(cohortRef: string, personId: string, updatedAt: string) {
  return { kind: "membership", person_ref: personId, cohort_ref: cohortRef, updated_at: updatedAt };
}

function deletedMembershipOf(cohortRef: string, personId: string, updatedAt: string) {
  return { ...membershipOf(cohortRef, personId, updatedAt), deleted: true };
}

describe("syncToKhenEtfi for memberships", () => {
  let environment: KhenEtfiTestEnvironment;

  before(async () => {
    environment = await startKhenEtfiTestEnvironment();
    await ensureStudyYearsAndPersonTypesExist();
  });

  after(() => environment.restore());

  beforeEach(() => {
    environment.core.received.length = 0;
  });

  afterEach(() => mock.restoreAll());

  function post(fixture: HasuraEventFixture): Promise<number> {
    return postToSyncToKhenEtfi(hasuraEventOf(fixture));
  }

  function assignmentPaths(): string[] {
    return environment.core.received
      .map((request) => request.path)
      .filter((path) => path.startsWith("/v1/integration/assignments/"));
  }

  function personsServicesRowOf(personId: string, serviceId: string) {
    return rowWhere(
      "public.persons_services",
      `person_id = '${personId}' and service_id = '${serviceId}'`,
    );
  }

  async function addToServiceAndPost(personId: string, serviceId: string): Promise<void> {
    await addPersonToService(personId, serviceId);
    await post({
      qualifiedTable: "public.persons_services",
      op: "INSERT",
      newRow: await personsServicesRowOf(personId, serviceId),
      createdAt: ADDED_AT,
    });
  }

  async function seedServiceWithYearClasses() {
    const serviceId = await seedServiceForYears(4, 6);

    return {
      serviceId,
      fourthYearClassId: await seedClass(serviceId, 4, 4),
      fifthYearClassId: await seedClass(serviceId, 5, 5),
    };
  }

  async function changePersonAndPost(personId: string, set: string): Promise<number> {
    const rowBefore = await tableRowOf("public.persons", personId);
    await runSql(`update public.persons set ${set} where id = '${personId}';`);

    return post({
      qualifiedTable: "public.persons",
      op: "UPDATE",
      oldRow: rowBefore,
      newRow: await tableRowOf("public.persons", personId),
      createdAt: CHANGED_AT,
    });
  }

  it("sends a person added to a service with the class of his year in it", async () => {
    const { serviceId, fourthYearClassId, fifthYearClassId } = await seedServiceWithYearClasses();
    const personId = await seedPersonInFamily({ studyYear: 4 });

    await addToServiceAndPost(personId, serviceId);

    assert.deepEqual(environment.core.bodiesPutTo(membershipPath(`svc:${serviceId}`, personId)), [
      membershipOf(`svc:${serviceId}`, personId, ADDED_UPDATED_AT),
    ]);
    assert.deepEqual(
      environment.core.bodiesPutTo(membershipPath(`cls:${fourthYearClassId}`, personId)),
      [membershipOf(`cls:${fourthYearClassId}`, personId, ADDED_UPDATED_AT)],
    );
    assert.deepEqual(environment.core.bodiesPutTo(membershipPath(`cls:${fifthYearClassId}`, personId)), []);
  });

  it("deletes the service and class memberships of a person removed from the service", async () => {
    const { serviceId, fourthYearClassId } = await seedServiceWithYearClasses();
    const personId = await seedPersonInFamily({ studyYear: 4 });
    await addToServiceAndPost(personId, serviceId);
    const row = await personsServicesRowOf(personId, serviceId);
    environment.core.received.length = 0;

    await runSql(`delete from public.persons_services where rel_id = '${row.rel_id}';`);
    await post({
      qualifiedTable: "public.persons_services",
      op: "DELETE",
      oldRow: row,
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(environment.core.bodiesPutTo(membershipPath(`svc:${serviceId}`, personId)), [
      deletedMembershipOf(`svc:${serviceId}`, personId, CHANGED_UPDATED_AT),
    ]);
    assert.deepEqual(
      environment.core.bodiesPutTo(membershipPath(`cls:${fourthYearClassId}`, personId)),
      [deletedMembershipOf(`cls:${fourthYearClassId}`, personId, CHANGED_UPDATED_AT)],
    );
  });

  it("sends a person added to a group, then deletes the membership when he leaves it", async () => {
    const serviceId = await seedServiceForYears(4, 6);
    const groupId = await seedGroup(serviceId);
    const personId = await seedPersonInFamily({ studyYear: 4 });
    await addPersonToService(personId, serviceId);
    await addPersonToGroup(personId, groupId);
    const row = await rowWhere(
      "public.persons_groups",
      `person_id = '${personId}' and group_id = '${groupId}'`,
    );

    await post({ qualifiedTable: "public.persons_groups", op: "INSERT", newRow: row, createdAt: ADDED_AT });
    await runSql(`delete from public.persons_groups where rel_id = '${row.rel_id}';`);
    await post({ qualifiedTable: "public.persons_groups", op: "DELETE", oldRow: row, createdAt: CHANGED_AT });

    assert.deepEqual(environment.core.bodiesPutTo(membershipPath(`grp:${groupId}`, personId)), [
      membershipOf(`grp:${groupId}`, personId, ADDED_UPDATED_AT),
      deletedMembershipOf(`grp:${groupId}`, personId, CHANGED_UPDATED_AT),
    ]);
  });

  it("moves a person who changes study year to the class of his new year", async () => {
    const { serviceId, fourthYearClassId, fifthYearClassId } = await seedServiceWithYearClasses();
    const groupId = await seedGroup(serviceId);
    const personId = await seedPersonInFamily({ studyYear: 4 });
    await addToServiceAndPost(personId, serviceId);
    await addPersonToGroup(personId, groupId);
    await post({
      qualifiedTable: "public.persons_groups",
      op: "INSERT",
      newRow: await rowWhere("public.persons_groups", `person_id = '${personId}'`),
      createdAt: ADDED_AT,
    });
    environment.core.received.length = 0;

    await changePersonAndPost(personId, "study_year_id = 5");

    assert.deepEqual(assignmentPaths().sort(), [
      membershipPath(`cls:${fifthYearClassId}`, personId),
      membershipPath(`cls:${fourthYearClassId}`, personId),
    ].sort());
    assert.deepEqual(
      environment.core.bodiesPutTo(membershipPath(`cls:${fourthYearClassId}`, personId)),
      [deletedMembershipOf(`cls:${fourthYearClassId}`, personId, CHANGED_UPDATED_AT)],
    );
    assert.deepEqual(
      environment.core.bodiesPutTo(membershipPath(`cls:${fifthYearClassId}`, personId)),
      [membershipOf(`cls:${fifthYearClassId}`, personId, CHANGED_UPDATED_AT)],
    );
  });

  it("deletes the class memberships of a soft-deleted person and keeps his service membership", async () => {
    const { serviceId, fourthYearClassId } = await seedServiceWithYearClasses();
    const personId = await seedPersonInFamily({ studyYear: 4 });
    await addToServiceAndPost(personId, serviceId);
    environment.core.received.length = 0;

    await changePersonAndPost(personId, "deleted_at = now()");

    assert.deepEqual(assignmentPaths(), [membershipPath(`cls:${fourthYearClassId}`, personId)]);
    assert.deepEqual(
      environment.core.bodiesPutTo(membershipPath(`cls:${fourthYearClassId}`, personId)),
      [deletedMembershipOf(`cls:${fourthYearClassId}`, personId, CHANGED_UPDATED_AT)],
    );
  });

  it("moves memberships to the people of a class's new year range", async () => {
    const serviceId = await seedServiceForYears(4, 6);
    const classId = await seedClass(serviceId, 4, 4);
    const fourthYearPersonId = await seedPersonInFamily({ studyYear: 4 });
    const fifthYearPersonId = await seedPersonInFamily({ studyYear: 5 });
    await addToServiceAndPost(fourthYearPersonId, serviceId);
    await addToServiceAndPost(fifthYearPersonId, serviceId);
    const classBefore = await tableRowOf("public.classes", classId);
    environment.core.received.length = 0;

    await runSql(
      `update public.classes set service_study_year = 5, service_study_year_to = 5 where id = '${classId}';`,
    );
    await post({
      qualifiedTable: "public.classes",
      op: "UPDATE",
      oldRow: classBefore,
      newRow: await tableRowOf("public.classes", classId),
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(
      environment.core.bodiesPutTo(membershipPath(`cls:${classId}`, fourthYearPersonId)),
      [deletedMembershipOf(`cls:${classId}`, fourthYearPersonId, CHANGED_UPDATED_AT)],
    );
    assert.deepEqual(
      environment.core.bodiesPutTo(membershipPath(`cls:${classId}`, fifthYearPersonId)),
      [membershipOf(`cls:${classId}`, fifthYearPersonId, CHANGED_UPDATED_AT)],
    );
  });

  it("deletes the memberships of a soft-deleted class", async () => {
    const serviceId = await seedServiceForYears(4, 6);
    const classId = await seedClass(serviceId, 4, 4);
    const personId = await seedPersonInFamily({ studyYear: 4 });
    await addToServiceAndPost(personId, serviceId);
    const classBefore = await tableRowOf("public.classes", classId);
    environment.core.received.length = 0;

    await softDeleteRow("public.classes", classId);
    await post({
      qualifiedTable: "public.classes",
      op: "UPDATE",
      oldRow: classBefore,
      newRow: await tableRowOf("public.classes", classId),
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(environment.core.bodiesPutTo(membershipPath(`cls:${classId}`, personId)), [
      deletedMembershipOf(`cls:${classId}`, personId, CHANGED_UPDATED_AT),
    ]);
  });

  it("sends no membership when only a class's name changes", async () => {
    const serviceId = await seedServiceForYears(4, 6);
    const classId = await seedClass(serviceId, 4, 4);
    await addToServiceAndPost(await seedPersonInFamily({ studyYear: 4 }), serviceId);
    const classBefore = await tableRowOf("public.classes", classId);
    environment.core.received.length = 0;

    await runSql(`update public.classes set name = 'renamed' where id = '${classId}';`);
    await post({
      qualifiedTable: "public.classes",
      op: "UPDATE",
      oldRow: classBefore,
      newRow: await tableRowOf("public.classes", classId),
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(assignmentPaths(), []);
  });

  it("resends a lost class membership's deletion with the same updated_at when Hasura retries", async () => {
    mock.method(console, "error", () => undefined);
    const { serviceId, fourthYearClassId } = await seedServiceWithYearClasses();
    const personId = await seedPersonInFamily({ studyYear: 4 });
    await addToServiceAndPost(personId, serviceId);
    const lostMembershipPath = membershipPath(`cls:${fourthYearClassId}`, personId);
    const rowBefore = await tableRowOf("public.persons", personId);
    await runSql(`update public.persons set study_year_id = 5 where id = '${personId}';`);
    const studyYearChange = hasuraEventOf({
      qualifiedTable: "public.persons",
      op: "UPDATE",
      oldRow: rowBefore,
      newRow: await tableRowOf("public.persons", personId),
      createdAt: CHANGED_AT,
    });

    environment.core.answerPathWith(lostMembershipPath, { status: 503 });
    const failedStatus = await postToSyncToKhenEtfi(studyYearChange);
    environment.core.answerPathWith(lostMembershipPath, null);
    const retriedStatus = await postToSyncToKhenEtfi(studyYearChange);

    assert.deepEqual([failedStatus, retriedStatus], [503, 200]);
    assert.deepEqual(environment.core.bodiesPutTo(lostMembershipPath), [
      membershipOf(`cls:${fourthYearClassId}`, personId, ADDED_UPDATED_AT),
      deletedMembershipOf(`cls:${fourthYearClassId}`, personId, CHANGED_UPDATED_AT),
      deletedMembershipOf(`cls:${fourthYearClassId}`, personId, CHANGED_UPDATED_AT),
    ]);
  });

  it("resends the same updated_at when Hasura retries a service membership", async () => {
    const serviceId = await seedServiceForYears(4, 6);
    const personId = await seedPersonInFamily({ studyYear: 4 });
    await addPersonToService(personId, serviceId);
    const insertEvent: HasuraEventFixture = {
      qualifiedTable: "public.persons_services",
      op: "INSERT",
      newRow: await personsServicesRowOf(personId, serviceId),
      createdAt: ADDED_AT,
    };

    await post(insertEvent);
    await post(insertEvent);

    const [firstBody, retriedBody] = environment.core.bodiesPutTo(
      membershipPath(`svc:${serviceId}`, personId),
    );
    assert.deepEqual(retriedBody, firstBody);
  });
});
