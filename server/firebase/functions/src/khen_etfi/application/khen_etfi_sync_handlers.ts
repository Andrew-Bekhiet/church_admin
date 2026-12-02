import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { HasuraTableEvent } from "../domain/hasura_table_event";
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
]);
