import {
  KhenEtfiRecord,
  deletedFlagOf,
  nameCutToCoreMaxLength,
} from "./khen_etfi_record";
import { personRef } from "./khen_etfi_ref";
import { khenEtfiStudyYearOf } from "./khen_etfi_study_year";

export const FATHER_PERSON_TYPE_NAME = "أب";
export const MOTHER_PERSON_TYPE_NAME = "أم";

export type KhenEtfiGender = "male" | "female";

export interface KhenEtfiContact {
  id: string;
  phone: string;
  isMainPhone: boolean;
  createdAt: string;
}

export interface KhenEtfiFamilyAdminContact extends KhenEtfiContact {
  personTypeName: string;
}

export interface KhenEtfiPersonFields {
  id: string;
  name: string;
  gender: boolean | null;
  birthdate: string | null;
  studyYear: number | null;
  familyId: string | null;
  isFamilyAdmin: boolean;
  deleted: boolean;
}

export interface KhenEtfiPersonContacts {
  ownContacts: KhenEtfiContact[];
  familyAdminContacts: KhenEtfiFamilyAdminContact[];
}

export type KhenEtfiPersonRecord = KhenEtfiPersonFields & KhenEtfiPersonContacts;

export interface KhenEtfiPersonPayload {
  name: string;
  gender: KhenEtfiGender | null;
  birth_date: string | null;
  study_year: number | null;
  family_ref: string | null;
  phones: { self: string[]; father: string[]; mother: string[] };
  deleted?: true;
}

export function khenEtfiGenderOf(gender: boolean | null): KhenEtfiGender | null {
  if (gender === null) return null;

  return gender ? "male" : "female";
}

export function khenEtfiPersonOf(
  person: KhenEtfiPersonRecord,
): KhenEtfiRecord<KhenEtfiPersonPayload> {
  return {
    ref: personRef(person.id),
    payload: {
      name: nameCutToCoreMaxLength(person.name),
      gender: khenEtfiGenderOf(person.gender),
      birth_date: person.birthdate,
      study_year: khenEtfiStudyYearOf(person.studyYear),
      family_ref: person.familyId,
      phones: {
        self: distinctPhonesMainFirstThenOldest(person.ownContacts),
        ...parentPhonesOf(person),
      },
      ...deletedFlagOf(person.deleted),
    },
  };
}

export function familyAdminContactIdsOfNeitherFatherNorMother(
  person: KhenEtfiPersonRecord,
): string[] {
  if (person.isFamilyAdmin) return [];

  return person.familyAdminContacts
    .filter((contact) =>
      contact.personTypeName !== FATHER_PERSON_TYPE_NAME &&
      contact.personTypeName !== MOTHER_PERSON_TYPE_NAME
    )
    .map((contact) => contact.id);
}

function parentPhonesOf(
  person: KhenEtfiPersonRecord,
): { father: string[]; mother: string[] } {
  if (person.isFamilyAdmin) return { father: [], mother: [] };

  return {
    father: distinctPhonesMainFirstThenOldest(
      familyAdminContactsOfType(person, FATHER_PERSON_TYPE_NAME),
    ),
    mother: distinctPhonesMainFirstThenOldest(
      familyAdminContactsOfType(person, MOTHER_PERSON_TYPE_NAME),
    ),
  };
}

function familyAdminContactsOfType(
  person: KhenEtfiPersonRecord,
  personTypeName: string,
): KhenEtfiFamilyAdminContact[] {
  return person.familyAdminContacts.filter(
    (contact) => contact.personTypeName === personTypeName,
  );
}

function distinctPhonesMainFirstThenOldest(contacts: KhenEtfiContact[]): string[] {
  return [...new Set(contactsMainFirstThenOldest(contacts).map((contact) => contact.phone))];
}

export function contactsMainFirstThenOldest<Contact extends KhenEtfiContact>(
  contacts: Contact[],
): Contact[] {
  return [...contacts].sort((a, b) =>
    byMainPhoneFirst(a, b) || byCreationTime(a, b) || byId(a, b)
  );
}

function byMainPhoneFirst(a: KhenEtfiContact, b: KhenEtfiContact): number {
  return Number(b.isMainPhone) - Number(a.isMainPhone);
}

function byCreationTime(a: KhenEtfiContact, b: KhenEtfiContact): number {
  return Date.parse(a.createdAt) - Date.parse(b.createdAt);
}

function byId(a: KhenEtfiContact, b: KhenEtfiContact): number {
  return a.id.localeCompare(b.id);
}
