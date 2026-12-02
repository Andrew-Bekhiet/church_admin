import { DateTime } from "luxon";
import { deletedFlagOf } from "./khen_etfi_record";
import {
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

export const CLASS_MEMBERSHIP_REF_PREFIX = "m:cls:";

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
