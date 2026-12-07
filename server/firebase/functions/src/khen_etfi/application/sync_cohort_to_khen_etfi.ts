import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import {
  loadKhenEtfiClass,
  loadKhenEtfiGroup,
  loadKhenEtfiService,
} from "../data/load_khen_etfi_cohorts";
import { HasuraTableEvent } from "../domain/hasura_table_event";
import {
  KhenEtfiCohortPayload,
  classCohortOf,
  groupCohortOf,
  serviceCohortOf,
} from "../domain/khen_etfi_cohort";
import {
  deletedClassOf,
  deletedGroupOf,
  deletedServiceOf,
  sourceRowId,
} from "../domain/khen_etfi_cohort_source_rows";
import {
  classCohortRef,
  groupCohortRef,
  serviceCohortRef,
} from "../domain/khen_etfi_ref";
import {
  KhenEtfiSendOutcome,
  KhenEtfiSendRequest,
  recordAndSendCurrentRecordToKhenEtfi,
} from "./record_and_send_current_record_to_khen_etfi";

export interface CohortSyncRequest extends KhenEtfiSendRequest {
  id: string;
  rowIfGone?: unknown;
}

function cohortSyncFor({
  refOf,
  currentPayloadOf,
}: {
  refOf: (id: string) => string;
  currentPayloadOf: (
    id: string,
    rowIfGone: unknown,
  ) => Promise<KhenEtfiCohortPayload | null>;
}) {
  return async (
    { id, eventTime, core, skipUnchanged, rowIfGone }: CohortSyncRequest,
  ): Promise<KhenEtfiSendOutcome> => {
    return recordAndSendCurrentRecordToKhenEtfi({
      kind: "cohort",
      ref: refOf(id),
      eventTime,
      core,
      skipUnchanged,
      currentPayload: () => currentPayloadOf(id, rowIfGone),
    });
  };
}

export const syncServiceToKhenEtfi = cohortSyncFor({
  refOf: serviceCohortRef,
  currentPayloadOf: async (id, rowIfGone) => {
    const service = await loadKhenEtfiService(id) ??
      (rowIfGone === undefined ? null : deletedServiceOf(rowIfGone));

    return service && serviceCohortOf(service).payload;
  },
});

export const syncGroupToKhenEtfi = cohortSyncFor({
  refOf: groupCohortRef,
  currentPayloadOf: async (id, rowIfGone) => {
    const group = await loadKhenEtfiGroup(id) ??
      (rowIfGone === undefined ? null : deletedGroupOf(rowIfGone));

    return group && groupCohortOf(group).payload;
  },
});

export const syncClassToKhenEtfi = cohortSyncFor({
  refOf: classCohortRef,
  currentPayloadOf: async (id, rowIfGone) => {
    const schoolClass = await loadKhenEtfiClass(id) ??
      (rowIfGone === undefined ? null : deletedClassOf(rowIfGone));

    return schoolClass && classCohortOf(schoolClass).payload;
  },
});

function eventHandlerFor(
  syncCohort: (request: CohortSyncRequest) => Promise<KhenEtfiSendOutcome>,
) {
  return async (
    event: HasuraTableEvent,
    core: KhenEtfiCoreClient,
  ): Promise<void> => {
    const latestEventRow = event.newRow ?? event.oldRow;
    const { id } = sourceRowId.parse(latestEventRow);

    await syncCohort({
      id,
      eventTime: event.eventTime,
      core,
      rowIfGone: latestEventRow,
    });
  };
}

export const syncServiceCohortOfEvent = eventHandlerFor(syncServiceToKhenEtfi);

export const syncGroupCohortOfEvent = eventHandlerFor(syncGroupToKhenEtfi);

export const syncClassCohortOfEvent = eventHandlerFor(syncClassToKhenEtfi);
