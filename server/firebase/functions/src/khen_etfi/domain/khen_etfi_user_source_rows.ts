import { z } from "zod";

export const APPROVED_PERMISSION = "approved";

export const READ_ALL_DATA_PERMISSION = "readAllData";
export const WRITE_ALL_DATA_PERMISSION = "writeAllData";
export const MANAGE_ALL_USERS_PERMISSION = "manageAllUsers";

export const CHURCH_WIDE_PERMISSIONS: readonly string[] = [
  READ_ALL_DATA_PERMISSION,
  WRITE_ALL_DATA_PERMISSION,
  MANAGE_ALL_USERS_PERMISSION,
];

export const PERMISSIONS_DECIDING_ASSIGNMENTS: readonly string[] = [
  APPROVED_PERMISSION,
  ...CHURCH_WIDE_PERMISSIONS,
];

export const usersDataSourceRow = z.object({
  uid: z.string(),
  auth_id: z.string().nullable(),
});

export const usersPermissionSourceRow = z.object({
  uid: z.string(),
  permission: z.string(),
});

export const personUserLinkSourceRow = z.object({
  id: z.string(),
  uid: z.string().nullable(),
});
