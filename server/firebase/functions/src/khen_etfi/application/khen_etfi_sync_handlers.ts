import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { HasuraTableEvent } from "../domain/hasura_table_event";
import {
  syncClassCohortOfEvent,
  syncGroupCohortOfEvent,
  syncServiceCohortOfEvent,
} from "./sync_cohort_to_khen_etfi";
import {
  sendNewCommunionDateOfEventUnlessFromKhenEtfi,
  sendNewConfessionDateOfEventUnlessFromKhenEtfi,
} from "./send_sacrament_dates_to_khen_etfi";
import {
  syncClassMembershipsOfClassesEvent,
  syncClassMembershipsOfPersonsEvent,
  syncMembershipsOfPersonsGroupsEvent,
  syncServiceAndClassMembershipsOfPersonsServicesEvent,
} from "./sync_memberships_of_events";
import { syncPersonsAffectedByContactsEvent } from "./sync_persons_affected_by_contacts_event";
import { syncPersonsAffectedByPersonsEvent } from "./sync_persons_affected_by_persons_event";
import {
  syncUserOfApprovalEvent,
  syncUsersOfUsersDataEvent,
} from "./sync_user_to_khen_etfi";
import { syncServantAssignmentOfUsersAdminOnEvent } from "./sync_servant_assignment_to_khen_etfi";
import { syncUsersAndServantAssignmentsRelinkedByPersonsEvent } from "./sync_users_and_servant_assignments_relinked_by_persons_event";

export type KhenEtfiSyncHandler = (
  event: HasuraTableEvent,
  core: KhenEtfiCoreClient,
) => Promise<void>;

export const khenEtfiSyncHandlersBySourceTable: ReadonlyMap<
  string,
  readonly KhenEtfiSyncHandler[]
> = new Map([
  [
    "public.persons",
    [
      syncPersonsAffectedByPersonsEvent,
      syncUsersAndServantAssignmentsRelinkedByPersonsEvent,
      syncClassMembershipsOfPersonsEvent,
    ],
  ],
  ["public.contacts", [syncPersonsAffectedByContactsEvent]],
  ["public.services", [syncServiceCohortOfEvent]],
  ["public.groups", [syncGroupCohortOfEvent]],
  [
    "public.classes",
    [syncClassCohortOfEvent, syncClassMembershipsOfClassesEvent],
  ],
  ["public.persons_services", [syncServiceAndClassMembershipsOfPersonsServicesEvent]],
  ["public.persons_groups", [syncMembershipsOfPersonsGroupsEvent]],
  ["auth.users_data", [syncUsersOfUsersDataEvent]],
  ["auth.users_permissions", [syncUserOfApprovalEvent]],
  ["auth.users_admin_on", [syncServantAssignmentOfUsersAdminOnEvent]],
  ["history.confession_history", [sendNewConfessionDateOfEventUnlessFromKhenEtfi]],
  ["history.kodas_history", [sendNewCommunionDateOfEventUnlessFromKhenEtfi]],
]);
