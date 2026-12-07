import { HUMAN_USER_TYPE } from "./khen_etfi_user";

export interface KhenEtfiAssignmentHolder {
  userType: string;
  personId: string | null;
  approved: boolean;
}

export function assignablePersonIdOf(
  { userType, personId, approved }: KhenEtfiAssignmentHolder,
): string | null {
  return userType === HUMAN_USER_TYPE && approved ? personId : null;
}
