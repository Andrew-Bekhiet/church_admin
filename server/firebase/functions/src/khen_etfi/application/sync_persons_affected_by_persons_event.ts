import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import {
  familyMemberIdsOf,
  isAnyFamilyAdminPersonType,
} from "../data/find_persons_sharing_family_phones";
import { HasuraTableEvent } from "../domain/hasura_table_event";
import {
  PersonSourceRow,
  changesFamilyTypeOrDeletion,
  personSourceRow,
} from "../domain/khen_etfi_person_source_rows";
import { syncPersonToKhenEtfi } from "./sync_person_to_khen_etfi";

export async function syncPersonsAffectedByPersonsEvent(
  event: HasuraTableEvent,
  core: KhenEtfiCoreClient,
): Promise<void> {
  const oldRow = event.oldRow && personSourceRow.parse(event.oldRow);
  const newRow = event.newRow && personSourceRow.parse(event.newRow);
  const latestRow = newRow ?? oldRow;

  if (latestRow === null) return;

  await syncPersonToKhenEtfi({
    personId: latestRow.id,
    eventTime: event.eventTime,
    core,
    rowIfGone: latestRow,
  });

  const familyIds = await familiesWhoseAdminPhonesMoved(oldRow, newRow);
  const otherMemberIds = (await familyMemberIdsOf(familyIds))
    .filter((memberId) => memberId !== latestRow.id);

  for (const memberId of otherMemberIds) {
    await syncPersonToKhenEtfi({
      personId: memberId,
      eventTime: event.eventTime,
      core,
    });
  }
}

async function familiesWhoseAdminPhonesMoved(
  oldRow: PersonSourceRow | null,
  newRow: PersonSourceRow | null,
): Promise<string[]> {
  if (!changesFamilyTypeOrDeletion(oldRow, newRow)) return [];

  const personTypeIds = nonNullDistinct([
    oldRow?.person_type_id,
    newRow?.person_type_id,
  ]);

  if (!(await isAnyFamilyAdminPersonType(personTypeIds))) return [];

  return nonNullDistinct([oldRow?.family_id, newRow?.family_id]);
}

function nonNullDistinct(values: (string | null | undefined)[]): string[] {
  return [
    ...new Set(values.filter((value): value is string => value != null)),
  ];
}
