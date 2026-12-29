import { AdminOnEntry } from "./caller_manages_scopes";

export interface CallerGrants {
  uid: string;
  permissions: string[];
  adminOn: AdminOnEntry[];
}

export function canOnboardUsers({ permissions }: CallerGrants): boolean {
  return permissions.includes("approved") &&
    (permissions.includes("manageAllUsers") || permissions.includes("onboardUsers"));
}
