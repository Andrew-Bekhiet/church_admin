import { z } from "zod";

export const APPROVED_PERMISSION = "approved";

export const PERMISSIONS_DECIDING_ASSIGNMENTS: readonly string[] = [APPROVED_PERMISSION];

export const usersDataSourceRow = z.object({ auth_id: z.string().nullable() });

export const usersPermissionSourceRow = z.object({
  uid: z.string(),
  permission: z.string(),
});

export const personUserLinkSourceRow = z.object({
  id: z.string(),
  uid: z.string().nullable(),
});
