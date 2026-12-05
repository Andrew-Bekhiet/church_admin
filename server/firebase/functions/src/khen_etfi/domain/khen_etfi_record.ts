export type KhenEtfiSyncKind = "person" | "cohort" | "user" | "assignment";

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
