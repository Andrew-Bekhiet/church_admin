import { DateTime } from "luxon";
import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import {
  currentClassIdsOfPerson,
  currentMemberIdsOfClass,
  isMemberOfCohort,
} from "../data/load_khen_etfi_memberships";
import { classMembershipsSentFor } from "../data/sent_khen_etfi_class_memberships";
import {
  KhenEtfiCohortId,
  cohortRefOf,
  currentMembershipPayload,
  idsWhoseClassMembershipToResend,
} from "../domain/khen_etfi_membership";
import { classCohortRef, membershipRef, personRef } from "../domain/khen_etfi_ref";
import {
  KhenEtfiSendOutcome,
  KhenEtfiSendRequest,
  recordAndSendCurrentRecordToKhenEtfi,
} from "./record_and_send_current_record_to_khen_etfi";

interface SyncRequest {
  eventTime: DateTime;
  core: KhenEtfiCoreClient;
}

export async function syncMembershipToKhenEtfi({
  personId,
  cohort,
  eventTime,
  core,
  skipUnchanged,
}: KhenEtfiSendRequest & {
  personId: string;
  cohort: KhenEtfiCohortId;
}): Promise<KhenEtfiSendOutcome> {
  return recordAndSendCurrentRecordToKhenEtfi({
    kind: "assignment",
    ref: membershipRef(cohortRefOf(cohort), personId),
    eventTime,
    core,
    skipUnchanged,
    currentPayload: async (sentBefore) =>
      currentMembershipPayload(
        { personId, cohort, isMember: await isMemberOfCohort(personId, cohort) },
        sentBefore,
      ),
  });
}

export async function syncClassMembershipsOfPersonToKhenEtfi({
  personId,
  eventTime,
  core,
}: SyncRequest & { personId: string }): Promise<void> {
  const sentBefore = await classMembershipsSentFor({ personRef: personRef(personId) });
  const classIds = idsWhoseClassMembershipToResend({
    currentIds: await currentClassIdsOfPerson(personId),
    sentBefore: sentBefore.map((sent) => ({ ...sent, id: sent.classId })),
    eventTime,
  });

  for (const classId of classIds) {
    await syncMembershipToKhenEtfi({
      personId,
      cohort: { kind: "class", id: classId },
      eventTime,
      core,
    });
  }
}

export async function syncClassMembershipsOfClassToKhenEtfi({
  classId,
  eventTime,
  core,
}: SyncRequest & { classId: string }): Promise<void> {
  const sentBefore = await classMembershipsSentFor({ cohortRef: classCohortRef(classId) });
  const personIds = idsWhoseClassMembershipToResend({
    currentIds: await currentMemberIdsOfClass(classId),
    sentBefore: sentBefore.map((sent) => ({ ...sent, id: sent.personId })),
    eventTime,
  });

  for (const personId of personIds) {
    await syncMembershipToKhenEtfi({
      personId,
      cohort: { kind: "class", id: classId },
      eventTime,
      core,
    });
  }
}
