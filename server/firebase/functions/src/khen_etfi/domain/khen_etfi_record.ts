export const KHEN_ETFI_SYNC_KINDS = ["cohort", "person", "user", "assignment"] as const;

export type KhenEtfiSyncKind = (typeof KHEN_ETFI_SYNC_KINDS)[number];

export interface KhenEtfiRecord<Payload> {
  ref: string;
  payload: Payload;
}

const CORE_NAME_MAX_LENGTH = 200;

export function nameCutToCoreMaxLength(name: string): string {
  return name.length > CORE_NAME_MAX_LENGTH
    ? name.slice(0, CORE_NAME_MAX_LENGTH)
    : name;
}

export function deletedFlagOf(deleted: boolean): { deleted?: true } {
  return deleted ? { deleted: true } : {};
}
