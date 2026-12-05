import { z } from "zod";
import { personRef } from "./khen_etfi_ref";

export const HUMAN_USER_TYPE = "human";

export type KhenEtfiUserState = "approved" | "pending" | "disabled";

export interface KhenEtfiUserPayload {
  person_ref: string;
  state: KhenEtfiUserState;
}

export interface KhenEtfiUserRecord {
  userType: string;
  personId: string | null;
  approved: boolean;
}

const userSentBefore = z.object({ person_ref: z.string() });

export function currentKhenEtfiUserPayload(
  user: KhenEtfiUserRecord | null,
  sentBefore: unknown | null,
): KhenEtfiUserPayload | null {
  if (user?.userType === HUMAN_USER_TYPE && user.personId !== null) {
    return {
      person_ref: personRef(user.personId),
      state: user.approved ? "approved" : "pending",
    };
  }

  if (sentBefore === null) return null;

  return {
    person_ref: userSentBefore.parse(sentBefore).person_ref,
    state: "disabled",
  };
}
