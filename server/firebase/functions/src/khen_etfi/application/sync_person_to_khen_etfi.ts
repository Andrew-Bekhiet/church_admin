import { DateTime } from "luxon";
import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { isAnyFamilyAdminPersonType } from "../data/find_persons_sharing_family_phones";
import {
  loadKhenEtfiPersonContacts,
  loadKhenEtfiPersonFields,
} from "../data/load_khen_etfi_person";
import {
  KhenEtfiPersonFields,
  KhenEtfiPersonRecord,
  familyAdminContactIdsOfNeitherFatherNorMother,
  khenEtfiPersonOf,
} from "../domain/khen_etfi_person";
import {
  PersonSourceRow,
  deletedPersonFieldsOf,
} from "../domain/khen_etfi_person_source_rows";
import { personRef } from "../domain/khen_etfi_ref";
import { recordAndSendCurrentRecordToKhenEtfi } from "./record_and_send_current_record_to_khen_etfi";

export async function syncPersonToKhenEtfi({
  personId,
  eventTime,
  core,
  rowIfGone,
}: {
  personId: string;
  eventTime: DateTime;
  core: KhenEtfiCoreClient;
  rowIfGone?: PersonSourceRow;
}): Promise<void> {
  await recordAndSendCurrentRecordToKhenEtfi({
    kind: "person",
    ref: personRef(personId),
    eventTime,
    core,
    currentPayload: async () => {
      const fields = await loadKhenEtfiPersonFields(personId) ??
        (rowIfGone ? await fieldsOfGonePerson(rowIfGone) : null);

      if (fields === null) return null;

      const contacts = await loadKhenEtfiPersonContacts(
        personId,
        fields.familyId,
      );
      const person = { ...fields, ...contacts };

      warnAboutFamilyAdminContactsOfNeitherFatherNorMother(person);

      return khenEtfiPersonOf(person).payload;
    },
  });
}

async function fieldsOfGonePerson(
  row: PersonSourceRow,
): Promise<KhenEtfiPersonFields> {
  const isFamilyAdmin = row.person_type_id !== null &&
    await isAnyFamilyAdminPersonType([row.person_type_id]);

  return deletedPersonFieldsOf(row, isFamilyAdmin);
}

function warnAboutFamilyAdminContactsOfNeitherFatherNorMother(
  person: KhenEtfiPersonRecord,
): void {
  const contactIds = familyAdminContactIdsOfNeitherFatherNorMother(person);

  if (contactIds.length === 0) return;

  console.warn(
    "Family-admin contacts match neither the father's nor the mother's person type, " +
      "so their phones are not sent to the Khen Etfi Core",
    { personId: person.id, contactIds },
  );
}
