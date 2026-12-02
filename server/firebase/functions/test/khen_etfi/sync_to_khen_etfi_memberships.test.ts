import assert from "node:assert/strict";
import { after, afterEach, before, beforeEach, describe, it, mock } from "node:test";
import {
  ensureStudyYearsAndPersonTypesExist,
  runSql,
  seedGroup,
  seedServiceForYears,
  tableRowOf,
} from "../support/local_hasura";
import { addPersonToGroup, addPersonToService, rowWhere, seedPersonInFamily } from "../support/khen_etfi_seeds";
import {
  ADDED_AT,
  ADDED_UPDATED_AT,
  CHANGED_AT,
  CHANGED_UPDATED_AT,
  addToServiceAndPost,
  assignmentPathsReceivedBy,
  changeRowAndPost,
  deletedMembershipOf,
  membershipOf,
  membershipPath,
  personsServicesRowOf,
  post,
  seedServiceWithYearClasses,
} from "../support/khen_etfi_membership_events";
import {
  HasuraEventFixture,
  KhenEtfiTestEnvironment,
  hasuraEventOf,
  postToSyncToKhenEtfi,
  startKhenEtfiTestEnvironment,
} from "../support/khen_etfi_webhook";

describe("syncToKhenEtfi for service, group and a person's class memberships", () => {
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

    await changeRowAndPost("public.persons", personId, "study_year_id = 5");

    assert.deepEqual(assignmentPathsReceivedBy(environment.core).sort(), [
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

    await changeRowAndPost("public.persons", personId, "deleted_at = now()");

    assert.deepEqual(assignmentPathsReceivedBy(environment.core), [membershipPath(`cls:${fourthYearClassId}`, personId)]);
    assert.deepEqual(
      environment.core.bodiesPutTo(membershipPath(`cls:${fourthYearClassId}`, personId)),
      [deletedMembershipOf(`cls:${fourthYearClassId}`, personId, CHANGED_UPDATED_AT)],
    );
  });

  it("deletes the class memberships of a hard-deleted person", async () => {
    const { serviceId, fourthYearClassId } = await seedServiceWithYearClasses();
    const personId = await seedPersonInFamily({ studyYear: 4 });
    await addToServiceAndPost(personId, serviceId);
    const personRow = await tableRowOf("public.persons", personId);
    environment.core.received.length = 0;

    await runSql(`delete from public.persons where id = '${personId}';`);
    await post({
      qualifiedTable: "public.persons",
      op: "DELETE",
      oldRow: personRow,
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(
      environment.core.bodiesPutTo(membershipPath(`cls:${fourthYearClassId}`, personId)),
      [deletedMembershipOf(`cls:${fourthYearClassId}`, personId, CHANGED_UPDATED_AT)],
    );
  });

  it("moves a service membership whose row changes service", async () => {
    const firstServiceId = await seedServiceForYears(4, 6);
    const secondServiceId = await seedServiceForYears(4, 6);
    const personId = await seedPersonInFamily({ studyYear: 4 });
    await addToServiceAndPost(personId, firstServiceId);
    const rowBefore = await personsServicesRowOf(personId, firstServiceId);
    environment.core.received.length = 0;

    await runSql(
      `update public.persons_services set service_id = '${secondServiceId}' where rel_id = '${rowBefore.rel_id}';`,
    );
    await post({
      qualifiedTable: "public.persons_services",
      op: "UPDATE",
      oldRow: rowBefore,
      newRow: await personsServicesRowOf(personId, secondServiceId),
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(environment.core.bodiesPutTo(membershipPath(`svc:${firstServiceId}`, personId)), [
      deletedMembershipOf(`svc:${firstServiceId}`, personId, CHANGED_UPDATED_AT),
    ]);
    assert.deepEqual(environment.core.bodiesPutTo(membershipPath(`svc:${secondServiceId}`, personId)), [
      membershipOf(`svc:${secondServiceId}`, personId, CHANGED_UPDATED_AT),
    ]);
  });

  it("moves a group membership whose row changes group", async () => {
    const serviceId = await seedServiceForYears(4, 6);
    const firstGroupId = await seedGroup(serviceId);
    const secondGroupId = await seedGroup(serviceId);
    const personId = await seedPersonInFamily({ studyYear: 4 });
    await addPersonToService(personId, serviceId);
    await addPersonToGroup(personId, firstGroupId);
    const rowBefore = await rowWhere("public.persons_groups", `person_id = '${personId}'`);
    await post({ qualifiedTable: "public.persons_groups", op: "INSERT", newRow: rowBefore, createdAt: ADDED_AT });
    environment.core.received.length = 0;

    await runSql(
      `update public.persons_groups set group_id = '${secondGroupId}' where rel_id = '${rowBefore.rel_id}';`,
    );
    await post({
      qualifiedTable: "public.persons_groups",
      op: "UPDATE",
      oldRow: rowBefore,
      newRow: await rowWhere("public.persons_groups", `person_id = '${personId}'`),
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(environment.core.bodiesPutTo(membershipPath(`grp:${firstGroupId}`, personId)), [
      deletedMembershipOf(`grp:${firstGroupId}`, personId, CHANGED_UPDATED_AT),
    ]);
    assert.deepEqual(environment.core.bodiesPutTo(membershipPath(`grp:${secondGroupId}`, personId)), [
      membershipOf(`grp:${secondGroupId}`, personId, CHANGED_UPDATED_AT),
    ]);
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
