import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { HasuraTableEvent } from "../domain/hasura_table_event";
import {
  syncClassCohortOfEvent,
  syncGroupCohortOfEvent,
  syncServiceCohortOfEvent,
} from "./sync_cohort_to_khen_etfi";
import { syncPersonsAffectedByContactsEvent } from "./sync_persons_affected_by_contacts_event";
import { syncPersonsAffectedByPersonsEvent } from "./sync_persons_affected_by_persons_event";

export type KhenEtfiSyncHandler = (
  event: HasuraTableEvent,
  core: KhenEtfiCoreClient,
) => Promise<void>;

export const khenEtfiSyncHandlersBySourceTable: ReadonlyMap<
  string,
  readonly KhenEtfiSyncHandler[]
> = new Map([
  ["public.persons", [syncPersonsAffectedByPersonsEvent]],
  ["public.contacts", [syncPersonsAffectedByContactsEvent]],
  ["public.services", [syncServiceCohortOfEvent]],
  ["public.groups", [syncGroupCohortOfEvent]],
  ["public.classes", [syncClassCohortOfEvent]],
]);
