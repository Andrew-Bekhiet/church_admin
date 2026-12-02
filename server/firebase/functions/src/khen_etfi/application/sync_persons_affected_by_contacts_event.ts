import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import {
  contactOwnerOf,
  familyMemberIdsOf,
} from "../data/find_persons_sharing_family_phones";
import { HasuraTableEvent } from "../domain/hasura_table_event";
import { contactSourceRow } from "../domain/khen_etfi_person_source_rows";
import { syncPersonToKhenEtfi } from "./sync_person_to_khen_etfi";

export async function syncPersonsAffectedByContactsEvent(
  event: HasuraTableEvent,
  core: KhenEtfiCoreClient,
): Promise<void> {
  const affectedPersonIds = new Set<string>();
  const affectedFamilyIds = new Set<string>();
  const contactRows = [event.oldRow, event.newRow]
    .filter((row) => row !== null)
    .map((row) => contactSourceRow.parse(row));

  for (const contact of contactRows) {
    if (contact.family_id) affectedFamilyIds.add(contact.family_id);

    if (!contact.person_id) continue;

    const owner = await contactOwnerOf(contact.person_id);

    if (owner === null) continue;

    affectedPersonIds.add(contact.person_id);

    if (owner.isFamilyAdmin && owner.familyId) {
      affectedFamilyIds.add(owner.familyId);
    }
  }

  for (const memberId of await familyMemberIdsOf([...affectedFamilyIds])) {
    affectedPersonIds.add(memberId);
  }

  for (const personId of affectedPersonIds) {
    await syncPersonToKhenEtfi({ personId, eventTime: event.eventTime, core });
  }
}
