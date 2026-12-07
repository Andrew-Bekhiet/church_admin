import { z } from "zod";
import { KhenEtfiContact, contactsMainFirstThenOldest } from "./khen_etfi_person";

const PUBLIC_E164_PHONE_DOMAIN_PATTERN = /^\+[1-9][0-9]{6,14}$/;

export const PERSON_UPDATE_REQUESTED_TYPE = "person.update_requested";

export const personUpdateRequested = z.object({
  person_ref: z.string(),
  approved_by_uid: z.string().nullish(),
  changes: z.object({
    name: z.string().min(1).nullish(),
    birth_date: z.iso.date().nullish(),
    gender: z.enum(["male", "female"]).nullish(),
    study_year: z.number().int().nullish(),
    phone: z.string().nullish(),
    father_phone: z.string().nullish(),
    mother_phone: z.string().nullish(),
  }),
});

export type KhenEtfiPersonChanges = z.infer<typeof personUpdateRequested>["changes"];

export type Parent = "father" | "mother";

export interface OwnedContact extends KhenEtfiContact {
  personId: string | null;
  familyId: string | null;
  personTypeId: string | null;
}

export interface PersonToUpdate {
  id: string;
  familyId: string | null;
  mainOwnContact: KhenEtfiContact | null;
  parentContacts: Record<Parent, OwnedContact[]>;
  parentPersonIds: Record<Parent, string[]>;
  parentPersonTypeIds: Record<Parent, string | null>;
}

export interface PersonChangesToWrite {
  personSet: Record<string, unknown>;
  deletedContactIds: string[];
  insertedContacts: Record<string, unknown>[];
  droppedChanges: string[];
}

export function changesNotSetByLaterUpdates(
  changes: KhenEtfiPersonChanges,
  fieldsSetByLaterUpdates: ReadonlySet<string>,
): { kept: KhenEtfiPersonChanges; setLater: string[] } {
  const fields = Object.keys(changes) as (keyof KhenEtfiPersonChanges)[];
  const setLater = fields.filter((field) => fieldsSetByLaterUpdates.has(field));
  const kept = Object.fromEntries(
    Object.entries(changes).filter(([field]) => !fieldsSetByLaterUpdates.has(field)),
  ) as KhenEtfiPersonChanges;

  return { kept, setLater };
}

export function personChangesToWriteOf(
  changes: KhenEtfiPersonChanges,
  person: PersonToUpdate,
  requestedStudyYearExists: boolean,
): PersonChangesToWrite {
  const written: PersonChangesToWrite = {
    personSet: {},
    deletedContactIds: [],
    insertedContacts: [],
    droppedChanges: [],
  };

  setPersonFields(changes, requestedStudyYearExists, written);
  replaceMainOwnPhone(changes.phone, person, written);
  replaceParentPhone("father", changes.father_phone, person, written);
  replaceParentPhone("mother", changes.mother_phone, person, written);

  return written;
}

function setPersonFields(
  changes: KhenEtfiPersonChanges,
  requestedStudyYearExists: boolean,
  written: PersonChangesToWrite,
): void {
  const { name, birth_date: birthDate, gender, study_year: studyYear } = changes;

  if (name) written.personSet.name = name;
  if (birthDate) written.personSet.birthdate = birthDate;
  if (gender) written.personSet.gender = gender === "male";

  for (const [field, value] of Object.entries({ name, birth_date: birthDate, gender })) {
    if (value === null) written.droppedChanges.push(`${field}=null`);
  }

  if (studyYear === null) {
    written.droppedChanges.push("study_year=null");
  } else if (studyYear !== undefined && requestedStudyYearExists) {
    written.personSet.studyYearId = studyYear;
  } else if (studyYear !== undefined) {
    written.droppedChanges.push(`study_year=${studyYear}`);
  }
}

function replaceMainOwnPhone(
  phone: string | null | undefined,
  person: PersonToUpdate,
  written: PersonChangesToWrite,
): void {
  if (phone === undefined) return;

  if (phone === null || !isE164Phone(phone)) {
    written.droppedChanges.push("phone");

    return;
  }

  const replaced = person.mainOwnContact;

  if (replaced?.phone === phone) return;

  if (replaced) written.deletedContactIds.push(replaced.id);
  written.insertedContacts.push({ personId: person.id, phone, isMainPhone: true });
}

function replaceParentPhone(
  parent: Parent,
  phone: string | null | undefined,
  person: PersonToUpdate,
  written: PersonChangesToWrite,
): void {
  if (phone === undefined) return;

  const parentPersonTypeId = person.parentPersonTypeIds[parent];
  const canHoldParentPhone = person.familyId !== null && parentPersonTypeId !== null;

  if (!canHoldParentPhone || (phone !== null && !isE164Phone(phone))) {
    written.droppedChanges.push(`${parent}_phone`);

    return;
  }

  const parentContacts = contactsMainFirstThenOldest(person.parentContacts[parent]);
  const unclaimedContacts = parentContacts.filter((contact) => contact.personId === null);
  const parentPersonId = parentPersonToHoldPhoneOf(person.parentPersonIds[parent], parentContacts);

  if (phone === null) {
    written.deletedContactIds.push(...unclaimedContacts.map((contact) => contact.id));
    if (parentPersonId !== null) written.droppedChanges.push(`${parent}_phone=null`);

    return;
  }

  const familyListsPhoneForParent = parentContacts.some((contact) => contact.phone === phone);

  if (parentPersonId !== null) {
    if (!familyListsPhoneForParent) addPhoneToParentPerson(parentPersonId, phone, parentContacts, written);

    return;
  }

  const [replaced] = unclaimedContacts;

  if (replaced?.phone === phone) return;

  if (replaced) written.deletedContactIds.push(replaced.id);
  written.insertedContacts.push({
    familyId: person.familyId,
    personTypeId: parentPersonTypeId,
    phone,
    isMainPhone: true,
  });
}

function parentPersonToHoldPhoneOf(
  parentPersonIds: string[],
  parentContactsMainFirstThenOldest: OwnedContact[],
): string | null {
  const firstOwnedContact = parentContactsMainFirstThenOldest.find(
    (contact) => contact.personId !== null && parentPersonIds.includes(contact.personId),
  );

  return firstOwnedContact?.personId ?? parentPersonIds[0] ?? null;
}

function addPhoneToParentPerson(
  parentPersonId: string,
  phone: string,
  parentContacts: OwnedContact[],
  written: PersonChangesToWrite,
): void {
  const ownContacts = parentContacts.filter((contact) => contact.personId === parentPersonId);

  written.insertedContacts.push({
    personId: parentPersonId,
    phone,
    isMainPhone: !ownContacts.some((contact) => contact.isMainPhone),
  });
}

function isE164Phone(phone: string): boolean {
  return PUBLIC_E164_PHONE_DOMAIN_PATTERN.test(phone);
}
