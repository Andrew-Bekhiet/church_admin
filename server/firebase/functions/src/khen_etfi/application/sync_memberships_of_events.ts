import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { HasuraTableEvent, HasuraTableRow } from "../domain/hasura_table_event";
import {
  CLASS_COLUMNS_DECIDING_CLASS_MEMBERSHIP,
  PERSON_COLUMNS_DECIDING_CLASS_MEMBERSHIP,
  isNewGoneOrChangedIn,
  personsGroupSourceRow,
  personsServiceSourceRow,
} from "../domain/khen_etfi_membership_source_rows";
import { sourceRowId } from "../domain/khen_etfi_cohort_source_rows";
import {
  syncClassMembershipsOfClassToKhenEtfi,
  syncClassMembershipsOfPersonToKhenEtfi,
  syncMembershipToKhenEtfi,
} from "./sync_membership_to_khen_etfi";

export async function syncMembershipsOfPersonsServicesEvent(
  event: HasuraTableEvent,
  core: KhenEtfiCoreClient,
): Promise<void> {
  const links = rowsOf(event).map((row) => personsServiceSourceRow.parse(row));
  const { eventTime } = event;

  for (const link of distinctBy(links, (l) => `${l.person_id}:${l.service_id}`)) {
    await syncMembershipToKhenEtfi({
      personId: link.person_id,
      cohort: { kind: "service", id: link.service_id },
      eventTime,
      core,
    });
  }

  for (const personId of new Set(links.map((link) => link.person_id))) {
    await syncClassMembershipsOfPersonToKhenEtfi({ personId, eventTime, core });
  }
}

export async function syncMembershipsOfPersonsGroupsEvent(
  event: HasuraTableEvent,
  core: KhenEtfiCoreClient,
): Promise<void> {
  const links = rowsOf(event).map((row) => personsGroupSourceRow.parse(row));

  for (const link of distinctBy(links, (l) => `${l.person_id}:${l.group_id}`)) {
    await syncMembershipToKhenEtfi({
      personId: link.person_id,
      cohort: { kind: "group", id: link.group_id },
      eventTime: event.eventTime,
      core,
    });
  }
}

export async function syncClassMembershipsOfPersonsEvent(
  event: HasuraTableEvent,
  core: KhenEtfiCoreClient,
): Promise<void> {
  if (
    !isNewGoneOrChangedIn(
      event.oldRow,
      event.newRow,
      PERSON_COLUMNS_DECIDING_CLASS_MEMBERSHIP,
    )
  ) return;

  const { id } = sourceRowId.parse(event.newRow ?? event.oldRow);

  await syncClassMembershipsOfPersonToKhenEtfi({
    personId: id,
    eventTime: event.eventTime,
    core,
  });
}

export async function syncClassMembershipsOfClassesEvent(
  event: HasuraTableEvent,
  core: KhenEtfiCoreClient,
): Promise<void> {
  if (
    !isNewGoneOrChangedIn(
      event.oldRow,
      event.newRow,
      CLASS_COLUMNS_DECIDING_CLASS_MEMBERSHIP,
    )
  ) return;

  const { id } = sourceRowId.parse(event.newRow ?? event.oldRow);

  await syncClassMembershipsOfClassToKhenEtfi({
    classId: id,
    eventTime: event.eventTime,
    core,
  });
}

function rowsOf(event: HasuraTableEvent): HasuraTableRow[] {
  return [event.oldRow, event.newRow].filter((row) => row !== null);
}

function distinctBy<Item>(items: Item[], keyOf: (item: Item) => string): Item[] {
  return [...new Map(items.map((item) => [keyOf(item), item])).values()];
}
