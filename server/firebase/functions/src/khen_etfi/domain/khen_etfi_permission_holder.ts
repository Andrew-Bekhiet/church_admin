import { ChurchWideGrantHolder, churchWidePermissionsOf } from "./khen_etfi_church_wide_assignment";
import {
  KhenEtfiServantPermission,
  ServantAssignmentRecord,
  currentServantAssignmentPayload,
} from "./khen_etfi_servant_assignment";

export interface KhenEtfiPermissionHolder {
  churchWideGrantHolder: ChurchWideGrantHolder;
  servantAssignments: ServantAssignmentRecord[];
}

export function holdsKhenEtfiPermission(
  { churchWideGrantHolder, servantAssignments }: KhenEtfiPermissionHolder,
  permission: KhenEtfiServantPermission,
): boolean {
  const permissionsTheCoreGives = [
    ...churchWidePermissionsOf(churchWideGrantHolder),
    ...servantAssignments.flatMap((assignment) =>
      currentServantAssignmentPayload(assignment, null)?.permissions ?? []
    ),
  ];

  return permissionsTheCoreGives.includes(permission);
}
