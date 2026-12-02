import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { HasuraTableEvent } from "../domain/hasura_table_event";
import {
  syncChurchWideAssignmentsOnGroupOfEvent,
  syncChurchWideAssignmentsOnServiceOfEvent,
} from "./sync_church_wide_assignments_to_khen_etfi";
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
import { syncUserAndAssignmentsOfPermissionsEvent } from "./sync_user_and_assignments_of_permissions_event";
import { syncUsersAndAssignmentsOfUsersDataEvent } from "./sync_user_to_khen_etfi";
import { syncServantAssignmentOfUsersAdminOnEvent } from "./sync_servant_assignment_to_khen_etfi";
import { syncUsersAndAssignmentsRelinkedByPersonsEvent } from "./sync_users_and_assignments_relinked_by_persons_event";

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
      syncUsersAndAssignmentsRelinkedByPersonsEvent,
      syncClassMembershipsOfPersonsEvent,
    ],
  ],
  ["public.contacts", [syncPersonsAffectedByContactsEvent]],
  ["public.services", [syncServiceCohortOfEvent, syncChurchWideAssignmentsOnServiceOfEvent]],
  ["public.groups", [syncGroupCohortOfEvent, syncChurchWideAssignmentsOnGroupOfEvent]],
  [
    "public.classes",
    [syncClassCohortOfEvent, syncClassMembershipsOfClassesEvent],
  ],
  ["public.persons_services", [syncServiceAndClassMembershipsOfPersonsServicesEvent]],
  ["public.persons_groups", [syncMembershipsOfPersonsGroupsEvent]],
  ["auth.users_data", [syncUsersAndAssignmentsOfUsersDataEvent]],
  ["auth.users_permissions", [syncUserAndAssignmentsOfPermissionsEvent]],
  ["auth.users_admin_on", [syncServantAssignmentOfUsersAdminOnEvent]],
  ["history.confession_history", [sendNewConfessionDateOfEventUnlessFromKhenEtfi]],
  ["history.kodas_history", [sendNewCommunionDateOfEventUnlessFromKhenEtfi]],
]);
