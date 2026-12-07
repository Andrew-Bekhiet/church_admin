import { DateTime } from "luxon";
import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { loadKhenEtfiGroup, loadKhenEtfiService } from "../data/load_khen_etfi_cohorts";
import {
  churchWideAssignmentsSentFor,
  churchWideServantAssignmentsSentOn,
  loadChurchWideGrantHolder,
  loadLiveChurchWideCohorts,
  loadReadAllDataHolders,
} from "../data/load_khen_etfi_church_wide_grants";
import { HasuraTableEvent } from "../domain/hasura_table_event";
import {
  ChurchWideCohortId,
  KhenEtfiChurchWideAssignmentPayload,
  churchWideAssignmentsOf,
  SentChurchWideAssignment,
  currentChurchWideAssignmentPayload,
  sentChurchWideAssignmentRefsToRecheck,
} from "../domain/khen_etfi_church_wide_assignment";
import { sourceRowId } from "../domain/khen_etfi_cohort_source_rows";
import { cohortRefOf } from "../domain/khen_etfi_membership";
import { isNewGoneOrChangedIn } from "../domain/khen_etfi_membership_source_rows";
import { KhenEtfiRecord } from "../domain/khen_etfi_record";
import { recordAndSendCurrentRecordToKhenEtfi } from "./record_and_send_current_record_to_khen_etfi";

const COHORT_COLUMNS_DECIDING_CHURCH_WIDE_ASSIGNMENTS = ["deleted_at"] as const;

interface ChurchWideSyncRequest {
  eventTime: DateTime;
  core: KhenEtfiCoreClient;
}

export async function syncChurchWideAssignmentsOfUserToKhenEtfi({
  uid,
  eventTime,
  core,
}: ChurchWideSyncRequest & { uid: string }): Promise<void> {
  const holder = await loadChurchWideGrantHolder(uid);
  const given = holder
    ? churchWideAssignmentsOf(holder, await loadLiveChurchWideCohorts())
    : [];

  await recordAndSendGivenAndSentChurchWideAssignments({
    given,
    sent: await churchWideAssignmentsSentFor(uid),
    eventTime,
    core,
  });
}

export async function syncChurchWideAssignmentsOnCohortToKhenEtfi({
  cohort,
  eventTime,
  core,
}: ChurchWideSyncRequest & { cohort: ChurchWideCohortId }): Promise<void> {
  const cohortRef = cohortRefOf(cohort);
  const liveCohorts = await isLiveCohort(cohort) ? [cohort] : [];
  const given = (await loadReadAllDataHolders())
    .flatMap((holder) => churchWideAssignmentsOf(holder, liveCohorts))
    .filter(({ payload }) => payload.kind === "servant" && payload.cohort_ref === cohortRef);

  await recordAndSendGivenAndSentChurchWideAssignments({
    given,
    sent: await churchWideServantAssignmentsSentOn(cohortRef),
    eventTime,
    core,
  });
}

function churchWideAssignmentsOnCohortOfEventAs(kind: ChurchWideCohortId["kind"]) {
  return async (event: HasuraTableEvent, core: KhenEtfiCoreClient): Promise<void> => {
    if (
      !isNewGoneOrChangedIn(
        event.oldRow,
        event.newRow,
        COHORT_COLUMNS_DECIDING_CHURCH_WIDE_ASSIGNMENTS,
      )
    ) return;

    const { id } = sourceRowId.parse(event.newRow ?? event.oldRow);

    await syncChurchWideAssignmentsOnCohortToKhenEtfi({
      cohort: { kind, id },
      eventTime: event.eventTime,
      core,
    });
  };
}

export const syncChurchWideAssignmentsOnServiceOfEvent = churchWideAssignmentsOnCohortOfEventAs("service");

export const syncChurchWideAssignmentsOnGroupOfEvent = churchWideAssignmentsOnCohortOfEventAs("group");

async function isLiveCohort({ kind, id }: ChurchWideCohortId): Promise<boolean> {
  const cohort = kind === "service" ? await loadKhenEtfiService(id) : await loadKhenEtfiGroup(id);

  return cohort !== null && !cohort.deleted;
}

async function recordAndSendGivenAndSentChurchWideAssignments({
  given,
  sent,
  eventTime,
  core,
}: ChurchWideSyncRequest & {
  given: KhenEtfiRecord<KhenEtfiChurchWideAssignmentPayload>[];
  sent: SentChurchWideAssignment[];
}): Promise<void> {
  const givenByRef = new Map(given.map(({ ref, payload }) => [ref, payload]));
  const sentRefsToRecheck = sentChurchWideAssignmentRefsToRecheck(sent, eventTime);

  for (const ref of new Set([...givenByRef.keys(), ...sentRefsToRecheck])) {
    await recordAndSendCurrentRecordToKhenEtfi({
      kind: "assignment",
      ref,
      eventTime,
      core,
      currentPayload: (sentBefore) =>
        Promise.resolve(currentChurchWideAssignmentPayload(givenByRef.get(ref) ?? null, sentBefore)),
    });
  }
}
