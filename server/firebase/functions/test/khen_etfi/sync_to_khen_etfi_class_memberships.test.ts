import assert from "node:assert/strict";
import { afterAll, beforeAll, beforeEach, describe, it } from "vitest";
import {
  ensureStudyYearsAndPersonTypesExist,
  runSql,
  seedClass,
  seedServiceForYears,
  tableRowOf,
} from "../support/local_hasura";
import { seedPersonInFamily } from "../support/khen_etfi_seeds";
import {
  CHANGED_AT,
  CHANGED_UPDATED_AT,
  assignmentPathsReceivedBy,
  changeRowAndPost,
  deletedMembershipOf,
  membershipOf,
  membershipPath,
  post,
  seedServiceAndClassMembershipsAlreadySent,
} from "../support/khen_etfi_membership_events";
import { KhenEtfiTestEnvironment, startKhenEtfiTestEnvironment } from "../support/khen_etfi_webhook";

describe("syncToKhenEtfi for the memberships of a class", () => {
  let environment: KhenEtfiTestEnvironment;

  beforeAll(async () => {
    environment = await startKhenEtfiTestEnvironment();
    await ensureStudyYearsAndPersonTypesExist();
  });

  afterAll(() => environment.restore());

  beforeEach(() => {
    environment.core.received.length = 0;
  });

  it("moves memberships to the people of a class's new year range", async () => {
    const serviceId = await seedServiceForYears(4, 6);
    const classId = await seedClass(serviceId, 4, 4);
    const fourthYearPersonId = await seedPersonInFamily({ studyYear: 4 });
    const fifthYearPersonId = await seedPersonInFamily({ studyYear: 5 });
    await seedServiceAndClassMembershipsAlreadySent(fourthYearPersonId, serviceId);
    await seedServiceAndClassMembershipsAlreadySent(fifthYearPersonId, serviceId);
    environment.core.received.length = 0;

    await changeRowAndPost(
      "public.classes",
      classId,
      "service_study_year = 5, service_study_year_to = 5",
    );

    assert.deepEqual(
      environment.core.acceptedBodiesPutTo(membershipPath(`cls:${classId}`, fourthYearPersonId)),
      [deletedMembershipOf(`cls:${classId}`, fourthYearPersonId, CHANGED_UPDATED_AT)],
    );
    assert.deepEqual(
      environment.core.acceptedBodiesPutTo(membershipPath(`cls:${classId}`, fifthYearPersonId)),
      [membershipOf(`cls:${classId}`, fifthYearPersonId, CHANGED_UPDATED_AT)],
    );
  });

  it("deletes the memberships of a soft-deleted class", async () => {
    const serviceId = await seedServiceForYears(4, 6);
    const classId = await seedClass(serviceId, 4, 4);
    const personId = await seedPersonInFamily({ studyYear: 4 });
    await seedServiceAndClassMembershipsAlreadySent(personId, serviceId);
    environment.core.received.length = 0;

    await changeRowAndPost("public.classes", classId, "deleted_at = now()");

    assert.deepEqual(environment.core.acceptedBodiesPutTo(membershipPath(`cls:${classId}`, personId)), [
      deletedMembershipOf(`cls:${classId}`, personId, CHANGED_UPDATED_AT),
    ]);
  });

  it("sends the memberships of a new class to the people of its year in the service", async () => {
    const serviceId = await seedServiceForYears(4, 6);
    const fourthYearPersonId = await seedPersonInFamily({ studyYear: 4 });
    const fifthYearPersonId = await seedPersonInFamily({ studyYear: 5 });
    await seedServiceAndClassMembershipsAlreadySent(fourthYearPersonId, serviceId);
    await seedServiceAndClassMembershipsAlreadySent(fifthYearPersonId, serviceId);
    environment.core.received.length = 0;

    const classId = await seedClass(serviceId, 4, 4);
    await post({
      qualifiedTable: "public.classes",
      op: "INSERT",
      newRow: await tableRowOf("public.classes", classId),
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(assignmentPathsReceivedBy(environment.core), [
      membershipPath(`cls:${classId}`, fourthYearPersonId),
    ]);
    assert.deepEqual(
      environment.core.acceptedBodiesPutTo(membershipPath(`cls:${classId}`, fourthYearPersonId)),
      [membershipOf(`cls:${classId}`, fourthYearPersonId, CHANGED_UPDATED_AT)],
    );
  });

  it("deletes the memberships of a hard-deleted class", async () => {
    const serviceId = await seedServiceForYears(4, 6);
    const classId = await seedClass(serviceId, 4, 4);
    const personId = await seedPersonInFamily({ studyYear: 4 });
    await seedServiceAndClassMembershipsAlreadySent(personId, serviceId);
    const classRow = await tableRowOf("public.classes", classId);
    environment.core.received.length = 0;

    await runSql(`delete from public.classes where id = '${classId}';`);
    await post({
      qualifiedTable: "public.classes",
      op: "DELETE",
      oldRow: classRow,
      createdAt: CHANGED_AT,
    });

    assert.deepEqual(environment.core.acceptedBodiesPutTo(membershipPath(`cls:${classId}`, personId)), [
      deletedMembershipOf(`cls:${classId}`, personId, CHANGED_UPDATED_AT),
    ]);
  });

  it("sends no membership when only a class's name changes", async () => {
    const serviceId = await seedServiceForYears(4, 6);
    const classId = await seedClass(serviceId, 4, 4);
    await seedServiceAndClassMembershipsAlreadySent(await seedPersonInFamily({ studyYear: 4 }), serviceId);
    environment.core.received.length = 0;

    const status = await changeRowAndPost("public.classes", classId, "name = 'renamed'");

    assert.equal(status, 200);
    assert.deepEqual(assignmentPathsReceivedBy(environment.core), []);
  });
});
