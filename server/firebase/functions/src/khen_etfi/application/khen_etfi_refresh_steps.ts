import { KhenEtfiCoreCollection } from "../core/khen_etfi_core_client";
import {
  KhenEtfiMembershipSource,
  authIdsOfEveryHumanUserWithAPerson,
  everyClassId,
  everyGroupId,
  everyGroupMembership,
  everyLiveClassMembership,
  everyPersonId,
  everyServiceId,
  everyServiceMembership,
  everyServiceOrGroupAssignmentPermissionId,
} from "../data/khen_etfi_source_records";
import { cohortOfRef, cohortRefOf, membershipOfRef } from "../domain/khen_etfi_membership";
import { KhenEtfiSyncKind } from "../domain/khen_etfi_record";
import {
  classCohortRef,
  groupCohortRef,
  membershipRef,
  permissionIdOfServantAssignmentRef,
  servantAssignmentRef,
  serviceCohortRef,
} from "../domain/khen_etfi_ref";
import {
  KhenEtfiSendOutcome,
  KhenEtfiSendRequest,
  sendCurrentRecordToKhenEtfi,
} from "./send_current_record_to_khen_etfi";
import {
  CohortSyncRequest,
  syncClassToKhenEtfi,
  syncGroupToKhenEtfi,
  syncServiceToKhenEtfi,
} from "./sync_cohort_to_khen_etfi";
import { syncMembershipToKhenEtfi } from "./sync_membership_to_khen_etfi";
import { syncPersonToKhenEtfi } from "./sync_person_to_khen_etfi";
import { syncServantAssignmentToKhenEtfi } from "./sync_servant_assignment_to_khen_etfi";
import { syncUserToKhenEtfi } from "./sync_user_to_khen_etfi";

export interface KhenEtfiRefreshStep {
  name: string;
  kind: KhenEtfiSyncKind;
  holdsSentRef: (ref: string) => boolean;
  currentRefs: () => Promise<string[]>;
  sendRef: (
    ref: string,
    isCurrent: boolean,
    request: KhenEtfiSendRequest,
  ) => Promise<KhenEtfiSendOutcome>;
}

function sendGoneRecordAsDeleted(
  kind: KhenEtfiSyncKind,
  collection: KhenEtfiCoreCollection,
  ref: string,
  request: KhenEtfiSendRequest,
): Promise<KhenEtfiSendOutcome> {
  return sendCurrentRecordToKhenEtfi({
    ...request,
    kind,
    collection,
    ref,
    currentPayload: async (sentBefore) =>
      sentBefore !== null && typeof sentBefore === "object"
        ? { ...sentBefore, deleted: true }
        : null,
  });
}

function cohortStep(
  name: string,
  refPrefix: string,
  everyId: () => Promise<string[]>,
  refOf: (id: string) => string,
  syncCohort: (request: CohortSyncRequest) => Promise<KhenEtfiSendOutcome>,
): KhenEtfiRefreshStep {
  return {
    name,
    kind: "cohort",
    holdsSentRef: (ref) => ref.startsWith(refPrefix),
    currentRefs: async () => (await everyId()).map(refOf),
    sendRef: (ref, isCurrent, request) => {
      const cohort = cohortOfRef(ref);

      if (cohort === null) throw new Error(`Not a cohort ref: ${ref}`);

      return isCurrent
        ? syncCohort({ ...request, id: cohort.id })
        : sendGoneRecordAsDeleted("cohort", "cohorts", ref, request);
    },
  };
}

function membershipStep(
  name: string,
  refPrefix: string,
  everyMembership: () => Promise<KhenEtfiMembershipSource[]>,
): KhenEtfiRefreshStep {
  return {
    name,
    kind: "assignment",
    holdsSentRef: (ref) => ref.startsWith(refPrefix),
    currentRefs: async () =>
      (await everyMembership()).map(({ personId, cohort }) =>
        membershipRef(cohortRefOf(cohort), personId)),
    sendRef: (ref, _isCurrent, request) => {
      const membership = membershipOfRef(ref);

      if (membership === null) throw new Error(`Not a membership ref: ${ref}`);

      return syncMembershipToKhenEtfi({ ...request, ...membership });
    },
  };
}

export const KHEN_ETFI_REFRESH_STEPS_IN_FIRST_SYNC_ORDER: readonly KhenEtfiRefreshStep[] = [
  cohortStep("services", "svc:", everyServiceId, serviceCohortRef, syncServiceToKhenEtfi),
  cohortStep("groups", "grp:", everyGroupId, groupCohortRef, syncGroupToKhenEtfi),
  cohortStep("classes", "cls:", everyClassId, classCohortRef, syncClassToKhenEtfi),
  {
    name: "persons",
    kind: "person",
    holdsSentRef: () => true,
    currentRefs: everyPersonId,
    sendRef: (ref, isCurrent, request) =>
      isCurrent
        ? syncPersonToKhenEtfi({ ...request, personId: ref })
        : sendGoneRecordAsDeleted("person", "people", ref, request),
  },
  {
    name: "users",
    kind: "user",
    holdsSentRef: () => true,
    currentRefs: authIdsOfEveryHumanUserWithAPerson,
    sendRef: (ref, _isCurrent, request) => syncUserToKhenEtfi({ ...request, authId: ref }),
  },
  membershipStep("service memberships", "m:svc:", everyServiceMembership),
  membershipStep("group memberships", "m:grp:", everyGroupMembership),
  membershipStep("class memberships", "m:cls:", everyLiveClassMembership),
  {
    name: "servant assignments",
    kind: "assignment",
    holdsSentRef: (ref) => permissionIdOfServantAssignmentRef(ref) !== null,
    currentRefs: async () =>
      (await everyServiceOrGroupAssignmentPermissionId()).map(servantAssignmentRef),
    sendRef: (ref, _isCurrent, request) => {
      const permissionId = permissionIdOfServantAssignmentRef(ref);

      if (permissionId === null) throw new Error(`Not a servant assignment ref: ${ref}`);

      return syncServantAssignmentToKhenEtfi({ ...request, permissionId });
    },
  },
];
