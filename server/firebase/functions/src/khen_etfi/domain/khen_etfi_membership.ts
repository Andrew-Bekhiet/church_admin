import { DateTime } from "luxon";
import { deletedFlagOf } from "./khen_etfi_record";
import {
  CLASS_COHORT_REF_PREFIX,
  GROUP_COHORT_REF_PREFIX,
  MEMBERSHIP_REF_PREFIX,
  SERVICE_COHORT_REF_PREFIX,
  classCohortRef,
  groupCohortRef,
  personRef,
  serviceCohortRef,
} from "./khen_etfi_ref";

export type KhenEtfiCohortKind = "service" | "group" | "class";

export interface KhenEtfiCohortId {
  kind: KhenEtfiCohortKind;
  id: string;
}

export interface KhenEtfiMembershipPayload {
  kind: "membership";
  person_ref: string;
  cohort_ref: string;
  deleted?: true;
}

export interface SentClassMembership {
  id: string;
  deleted: boolean;
  updatedAt: DateTime;
}

export function cohortRefOf({ kind, id }: KhenEtfiCohortId): string {
  switch (kind) {
    case "service":
      return serviceCohortRef(id);
    case "group":
      return groupCohortRef(id);
    case "class":
      return classCohortRef(id);
  }
}

const COHORT_REF_PREFIX_OF_KIND: Record<KhenEtfiCohortKind, string> = {
  service: SERVICE_COHORT_REF_PREFIX,
  group: GROUP_COHORT_REF_PREFIX,
  class: CLASS_COHORT_REF_PREFIX,
};

export function cohortIdOfRef(cohortRef: string): KhenEtfiCohortId | null {
  for (const [kind, prefix] of Object.entries(COHORT_REF_PREFIX_OF_KIND)) {
    const id = cohortRef.startsWith(prefix) ? cohortRef.slice(prefix.length) : "";

    if (id !== "") return { kind: kind as KhenEtfiCohortKind, id };
  }

  return null;
}

export function membershipOfRef(
  ref: string,
): { cohort: KhenEtfiCohortId; personId: string } | null {
  const cohortWithPersonId = ref.startsWith(MEMBERSHIP_REF_PREFIX)
    ? cohortIdOfRef(ref.slice(MEMBERSHIP_REF_PREFIX.length))
    : null;
  const [, cohortId, personId] = /^([^:]+):(.+)$/.exec(cohortWithPersonId?.id ?? "") ?? [];

  if (cohortWithPersonId === null || cohortId === undefined) return null;

  return { cohort: { kind: cohortWithPersonId.kind, id: cohortId }, personId };
}

export function currentMembershipPayload(
  { personId, cohort, isMember }: {
    personId: string;
    cohort: KhenEtfiCohortId;
    isMember: boolean;
  },
  sentBefore: unknown | null,
): KhenEtfiMembershipPayload | null {
  if (!isMember && sentBefore === null) return null;

  return {
    kind: "membership",
    person_ref: personRef(personId),
    cohort_ref: cohortRefOf(cohort),
    ...deletedFlagOf(!isMember),
  };
}

export function idsWhoseClassMembershipToResend({
  currentIds,
  sentBefore,
  eventTime,
}: {
  currentIds: string[];
  sentBefore: SentClassMembership[];
  eventTime: DateTime;
}): string[] {
  const deletionsThisEventMayHaveRecorded = (sent: SentClassMembership) =>
    sent.deleted && sent.updatedAt >= eventTime;
  const sentIdsToRecheck = sentBefore
    .filter((sent) => !sent.deleted || deletionsThisEventMayHaveRecorded(sent))
    .map((sent) => sent.id);

  return [...new Set([...currentIds, ...sentIdsToRecheck])];
}
