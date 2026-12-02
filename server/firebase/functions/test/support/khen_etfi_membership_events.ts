import { runSql, seedClass, seedServiceForYears, tableRowOf } from "./local_hasura";
import { addPersonToService, rowWhere } from "./khen_etfi_seeds";
import { FakeKhenEtfiCore } from "./fake_khen_etfi_core";
import { HasuraEventFixture, hasuraEventOf, postToSyncToKhenEtfi } from "./khen_etfi_webhook";

export const ADDED_AT = "2026-11-21T09:00:00.123456";
export const CHANGED_AT = "2026-11-22T10:30:00.654321";
export const ADDED_UPDATED_AT = "2026-11-21T09:00:00.123Z";
export const CHANGED_UPDATED_AT = "2026-11-22T10:30:00.654Z";

export function membershipPath(cohortRef: string, personId: string): string {
  return `/v1/integration/assignments/m:${cohortRef}:${personId}`;
}

export function membershipOf(cohortRef: string, personId: string, updatedAt: string) {
  return { kind: "membership", person_ref: personId, cohort_ref: cohortRef, updated_at: updatedAt };
}

export function deletedMembershipOf(cohortRef: string, personId: string, updatedAt: string) {
  return { ...membershipOf(cohortRef, personId, updatedAt), deleted: true };
}

export function post(fixture: HasuraEventFixture): Promise<number> {
  return postToSyncToKhenEtfi(hasuraEventOf(fixture));
}

export function assignmentPathsReceivedBy(core: FakeKhenEtfiCore): string[] {
  return core.received
    .map((request) => request.path)
    .filter((path) => path.startsWith("/v1/integration/assignments/"));
}

export function personsServicesRowOf(personId: string, serviceId: string) {
  return rowWhere(
    "public.persons_services",
    `person_id = '${personId}' and service_id = '${serviceId}'`,
  );
}

export async function seedServiceAndClassMembershipsAlreadySent(
  personId: string,
  serviceId: string,
): Promise<void> {
  await addPersonToService(personId, serviceId);
  await post({
    qualifiedTable: "public.persons_services",
    op: "INSERT",
    newRow: await personsServicesRowOf(personId, serviceId),
    createdAt: ADDED_AT,
  });
}

export async function seedServiceWithYearClasses() {
  const serviceId = await seedServiceForYears(4, 6);

  return {
    serviceId,
    fourthYearClassId: await seedClass(serviceId, 4, 4),
    fifthYearClassId: await seedClass(serviceId, 5, 5),
  };
}

export async function changeRowAndPost(
  qualifiedTable: "public.persons" | "public.classes",
  id: string,
  set: string,
): Promise<number> {
  const rowBefore = await tableRowOf(qualifiedTable, id);
  await runSql(`update ${qualifiedTable} set ${set} where id = '${id}';`);

  return post({
    qualifiedTable,
    op: "UPDATE",
    oldRow: rowBefore,
    newRow: await tableRowOf(qualifiedTable, id),
    createdAt: CHANGED_AT,
  });
}
