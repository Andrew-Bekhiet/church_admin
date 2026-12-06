import { DateTime } from "luxon";
import { z } from "zod";
import { KhenEtfiAssignmentHolder, assignablePersonIdOf } from "./khen_etfi_assignment_holder";
import { KhenEtfiCohortId, cohortRefOf } from "./khen_etfi_membership";
import { KhenEtfiRecord } from "./khen_etfi_record";
import {
  churchWideServantAssignmentRef,
  personRef,
  priestAssignmentRef,
} from "./khen_etfi_ref";
import {
  KhenEtfiServantAssignmentPayload,
  KhenEtfiServantPermission,
  servantAssignmentSentBefore,
} from "./khen_etfi_servant_assignment";
import {
  MANAGE_ALL_USERS_PERMISSION,
  READ_ALL_DATA_PERMISSION,
  WRITE_ALL_DATA_PERMISSION,
} from "./khen_etfi_user_source_rows";

export interface ChurchWideGrantHolder extends KhenEtfiAssignmentHolder {
  uid: string;
  grants: readonly string[];
}

export type ChurchWideCohortId = KhenEtfiCohortId & { kind: "service" | "group" };

export interface KhenEtfiPriestAssignmentPayload {
  kind: "priest";
  person_ref: string;
  deleted?: true;
}

export interface SentChurchWideAssignment {
  ref: string;
  deleted: boolean;
  updatedAt: DateTime;
}

export type KhenEtfiChurchWideAssignmentPayload =
  | KhenEtfiPriestAssignmentPayload
  | KhenEtfiServantAssignmentPayload;

const churchWideAssignmentSentBefore = z.union([
  z.object({ kind: z.literal("priest"), person_ref: z.string() }),
  servantAssignmentSentBefore,
]);

export function churchWideAssignmentsOf(
  holder: ChurchWideGrantHolder,
  cohorts: readonly ChurchWideCohortId[],
): KhenEtfiRecord<KhenEtfiChurchWideAssignmentPayload>[] {
  const personId = assignablePersonIdOf(holder);
  const { readsAllData, writesAllData, managesAllUsers } = grantsTakingEffectOf(holder.grants);

  if (personId === null || !readsAllData) return [];

  if (managesAllUsers) {
    return [{
      ref: priestAssignmentRef(holder.uid),
      payload: { kind: "priest", person_ref: personRef(personId) },
    }];
  }

  const permissions: KhenEtfiServantPermission[] = writesAllData ? ["view", "set_rule"] : ["view"];

  return cohorts.map((cohort) => ({
    ref: churchWideServantAssignmentRef(holder.uid, cohortRefOf(cohort)),
    payload: {
      kind: "servant",
      person_ref: personRef(personId),
      cohort_ref: cohortRefOf(cohort),
      scope: { gender: null, study_year: null },
      permissions,
    },
  }));
}

export function churchWidePermissionsOf(holder: ChurchWideGrantHolder): KhenEtfiServantPermission[] {
  if (assignablePersonIdOf(holder) === null) return [];

  const { readsAllData, writesAllData, managesAllUsers } = grantsTakingEffectOf(holder.grants);

  return [
    ...(readsAllData ? ["view" as const] : []),
    ...(writesAllData ? ["set_rule" as const] : []),
    ...(managesAllUsers ? ["follow_servants" as const] : []),
  ];
}

export function currentChurchWideAssignmentPayload(
  given: KhenEtfiChurchWideAssignmentPayload | null,
  sentBefore: unknown | null,
): KhenEtfiChurchWideAssignmentPayload | null {
  if (given !== null) return given;

  if (sentBefore === null) return null;

  return { ...churchWideAssignmentSentBefore.parse(sentBefore), deleted: true };
}

export function sentChurchWideAssignmentRefsToRecheck(
  sent: readonly SentChurchWideAssignment[],
  eventTime: DateTime,
): string[] {
  const isDeletionThisEventMayHaveRecorded = (assignment: SentChurchWideAssignment) =>
    assignment.deleted && assignment.updatedAt >= eventTime;

  return sent
    .filter((assignment) => !assignment.deleted || isDeletionThisEventMayHaveRecorded(assignment))
    .map((assignment) => assignment.ref);
}

function grantsTakingEffectOf(grants: readonly string[]) {
  const readsAllData = grants.includes(READ_ALL_DATA_PERMISSION);
  const writesAllData = readsAllData && grants.includes(WRITE_ALL_DATA_PERMISSION);
  const managesAllUsers = writesAllData && grants.includes(MANAGE_ALL_USERS_PERMISSION);

  return { readsAllData, writesAllData, managesAllUsers };
}
