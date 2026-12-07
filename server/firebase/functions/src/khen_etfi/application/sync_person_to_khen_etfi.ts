import { isAnyFamilyAdminPersonType } from "../data/find_persons_sharing_family_phones";
import {
  loadKhenEtfiPersonContacts,
  loadKhenEtfiPersonFields,
} from "../data/load_khen_etfi_person";
import {
  KhenEtfiPersonFields,
  khenEtfiPersonOf,
} from "../domain/khen_etfi_person";
import {
  PersonSourceRow,
  deletedPersonFieldsOf,
} from "../domain/khen_etfi_person_source_rows";
import { personRef } from "../domain/khen_etfi_ref";
import {
  KhenEtfiSendOutcome,
  KhenEtfiSendRequest,
  recordAndSendCurrentRecordToKhenEtfi,
} from "./record_and_send_current_record_to_khen_etfi";

export async function syncPersonToKhenEtfi({
  personId,
  eventTime,
  core,
  skipUnchanged,
  rowIfGone,
}: KhenEtfiSendRequest & {
  personId: string;
  rowIfGone?: PersonSourceRow;
}): Promise<KhenEtfiSendOutcome> {
  return recordAndSendCurrentRecordToKhenEtfi({
    kind: "person",
    ref: personRef(personId),
    eventTime,
    core,
    skipUnchanged,
    currentPayload: async () => {
      const fields = await loadKhenEtfiPersonFields(personId) ??
        (rowIfGone ? await fieldsOfGonePerson(rowIfGone) : null);

      if (fields === null) return null;

      const contacts = await loadKhenEtfiPersonContacts(
        personId,
        fields.familyId,
      );
      return khenEtfiPersonOf({ ...fields, ...contacts }).payload;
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
