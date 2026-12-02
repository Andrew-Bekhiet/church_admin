import { DateTime } from "luxon";
import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import {
  loadKhenEtfiPersonContacts,
  loadKhenEtfiPersonFields,
} from "../data/load_khen_etfi_person";
import { khenEtfiPersonOf } from "../domain/khen_etfi_person";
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
    collection: "people",
    ref: personRef(personId),
    eventTime,
    core,
    currentPayload: async () => {
      const fields = await loadKhenEtfiPersonFields(personId) ??
        (rowIfGone ? deletedPersonFieldsOf(rowIfGone) : null);

      if (fields === null) return null;

      const contacts = await loadKhenEtfiPersonContacts(
        personId,
        fields.familyId,
      );

      return khenEtfiPersonOf({ ...fields, ...contacts }).payload;
    },
  });
}
