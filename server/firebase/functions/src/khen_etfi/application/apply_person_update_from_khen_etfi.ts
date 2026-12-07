import { DateTime } from "luxon";
import { humanUserUidOfAuthId } from "../data/human_user_uid_of_auth_id";
import { isPersonStillHeld } from "../data/is_person_still_held";
import { isStudyYearDefined } from "../data/is_study_year_defined";
import { khenEtfiBotUid } from "../data/khen_etfi_bot";
import {
  fieldsChangedByPersonEventsOccurredAfter,
  recordCoreEventWithChangesUnlessRecorded,
} from "../data/khen_etfi_core_events_inbox";
import { loadPersonToUpdateFromKhenEtfi } from "../data/load_person_to_update_from_khen_etfi";
import { CoreEvent, CoreEventOutcome } from "../domain/core_event";
import {
  PERSON_UPDATE_REQUESTED_TYPE,
  PersonChangesToWrite,
  changesNotSetByLaterUpdates,
  personChangesToWriteOf,
  personUpdateRequested,
} from "../domain/khen_etfi_person_update";

export async function applyPersonUpdateFromKhenEtfi(
  event: CoreEvent,
  now: DateTime,
): Promise<CoreEventOutcome> {
  const parsed = personUpdateRequested.safeParse(event.data);

  if (!parsed.success) return "malformed";

  const { person_ref: personRef, approved_by_uid: approvedByUid, changes } = parsed.data;
  const person = await isPersonStillHeld(personRef)
    ? await loadPersonToUpdateFromKhenEtfi(personRef)
    : null;

  if (!person) return "ignored";

  const { kept, setLater } = changesNotSetByLaterUpdates(
    changes,
    await fieldsChangedByPersonEventsOccurredAfter({
      type: PERSON_UPDATE_REQUESTED_TYPE,
      personRef,
      occurredAt: event.occurred_at,
    }),
  );

  if (setLater.length > 0) {
    console.warn("Skipped Khen Etfi changes a later approved edit already set", event.id, setLater);
  }

  const requestedStudyYearExists = kept.study_year != null &&
    await isStudyYearDefined(kept.study_year);
  const toWrite = personChangesToWriteOf(kept, person, requestedStudyYearExists);

  if (toWrite.droppedChanges.length > 0) {
    console.warn(
      "Dropped Khen Etfi changes Church Admin cannot hold",
      event.id,
      toWrite.droppedChanges,
    );
  }

  const recorded = await recordCoreEventWithChangesUnlessRecorded(event, now, {
    operationName: "applyKhenEtfiPersonUpdate",
    ...mutationPartsOf(person.id, toWrite),
    asUser: await approverUidOrKhenEtfiBotUid(approvedByUid),
  });

  return recorded === "recorded" ? "applied" : "already_recorded";
}

async function approverUidOrKhenEtfiBotUid(approvedByUid: string | null | undefined): Promise<string> {
  const approvingServantUid = approvedByUid ? await humanUserUidOfAuthId(approvedByUid) : null;

  return approvingServantUid ?? await khenEtfiBotUid();
}

function mutationPartsOf(personId: string, toWrite: PersonChangesToWrite) {
  const variableDefinitions: string[] = [];
  const fields: string[] = [];
  const variables: Record<string, unknown> = {};

  const changesPersonFields = Object.keys(toWrite.personSet).length > 0;
  const changesContactsOnly = !changesPersonFields &&
    toWrite.deletedContactIds.length + toWrite.insertedContacts.length > 0;

  if (changesPersonFields) {
    variableDefinitions.push("$personId: uuid!", "$personSet: PersonsSetInput!");
    fields.push("updatePersonsByPk(pkColumns: { id: $personId }, _set: $personSet) { id }");
    Object.assign(variables, { personId, personSet: toWrite.personSet });
  }

  if (changesContactsOnly) {
    variableDefinitions.push("$personId: uuid!");
    fields.push(
      "insertHistoryEditHistoryOne(object: { table: \"persons\", recordId: $personId }) { auditId }",
    );
    variables.personId = personId;
  }

  if (toWrite.deletedContactIds.length > 0) {
    variableDefinitions.push("$deletedContactIds: [uuid!]!");
    fields.push("deleteContacts(where: { id: { _in: $deletedContactIds } }) { affectedRows }");
    variables.deletedContactIds = toWrite.deletedContactIds;
  }

  if (toWrite.insertedContacts.length > 0) {
    variableDefinitions.push("$insertedContacts: [ContactsInsertInput!]!");
    fields.push("insertContacts(objects: $insertedContacts) { affectedRows }");
    variables.insertedContacts = toWrite.insertedContacts;
  }

  return {
    variableDefinitions: variableDefinitions.join("\n"),
    fields: fields.join("\n"),
    variables,
  };
}
