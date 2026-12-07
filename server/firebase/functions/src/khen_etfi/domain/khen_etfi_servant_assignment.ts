import { z } from "zod";
import { KhenEtfiAssignmentHolder, assignablePersonIdOf } from "./khen_etfi_assignment_holder";
import { KhenEtfiCohortId, cohortRefOf } from "./khen_etfi_membership";
import { KhenEtfiGender, khenEtfiGenderOf } from "./khen_etfi_person";
import { personRef } from "./khen_etfi_ref";
import { canCoreHoldScopeStudyYear } from "./khen_etfi_study_year";

export const KHEN_ETFI_SERVANT_PERMISSIONS = ["view", "set_rule", "follow_servants"] as const;

export type KhenEtfiServantPermission = typeof KHEN_ETFI_SERVANT_PERMISSIONS[number];

export interface ServantAssignmentRecord {
  servant: KhenEtfiAssignmentHolder;
  cohort: (KhenEtfiCohortId & { kind: "service" | "group" }) | null;
  serviceGender: boolean | null;
  serviceStudyYear: number | null;
  allowEdit: boolean;
  adminOnUsers: boolean;
}

export interface KhenEtfiServantAssignmentPayload {
  kind: "servant";
  person_ref: string;
  cohort_ref: string;
  scope: { gender: KhenEtfiGender | null; study_year: number | null };
  permissions: KhenEtfiServantPermission[];
  deleted?: true;
}

export const servantAssignmentSentBefore = z.object({
  kind: z.literal("servant"),
  person_ref: z.string(),
  cohort_ref: z.string(),
  scope: z.object({
    gender: z.enum(["male", "female"]).nullable(),
    study_year: z.number().nullable(),
  }),
  permissions: z.array(z.enum(KHEN_ETFI_SERVANT_PERMISSIONS)),
});

export function currentServantAssignmentPayload(
  assignment: ServantAssignmentRecord | null,
  sentBefore: unknown | null,
): KhenEtfiServantAssignmentPayload | null {
  const servantPersonId = assignment && assignablePersonIdOf(assignment.servant);

  if (
    servantPersonId &&
    assignment?.cohort &&
    !hasScopeStudyYearTheCoreCannotHold(assignment)
  ) {
    return {
      kind: "servant",
      person_ref: personRef(servantPersonId),
      cohort_ref: cohortRefOf(assignment.cohort),
      scope: assignment.cohort.kind === "service"
        ? {
          gender: khenEtfiGenderOf(assignment.serviceGender),
          study_year: assignment.serviceStudyYear,
        }
        : { gender: null, study_year: null },
      permissions: permissionsOf(assignment),
    };
  }

  if (sentBefore === null) return null;

  return { ...servantAssignmentSentBefore.parse(sentBefore), deleted: true };
}

export function isKhenEtfiServantPermission(name: string): name is KhenEtfiServantPermission {
  return (KHEN_ETFI_SERVANT_PERMISSIONS as readonly string[]).includes(name);
}

export function hasScopeStudyYearTheCoreCannotHold(
  { cohort, serviceStudyYear }: ServantAssignmentRecord,
): boolean {
  return cohort?.kind === "service" && !canCoreHoldScopeStudyYear(serviceStudyYear);
}

function permissionsOf(
  { allowEdit, adminOnUsers }: ServantAssignmentRecord,
): KhenEtfiServantPermission[] {
  return [
    "view",
    ...(allowEdit ? ["set_rule" as const] : []),
    ...(adminOnUsers ? ["follow_servants" as const] : []),
  ];
}
