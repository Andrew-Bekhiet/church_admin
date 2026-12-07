import { DateTime } from "luxon";
import { isDeepStrictEqual } from "node:util";

export interface StoredKhenEtfiSyncState {
  payload: unknown;
  updatedAt: DateTime;
}

export interface UpdatedAtToRecord {
  changed: boolean;
  updatedAt: DateTime;
}

export function updatedAtToRecord(
  stored: StoredKhenEtfiSyncState | null,
  currentPayload: unknown,
  eventTime: DateTime,
): UpdatedAtToRecord {
  if (stored === null) return { changed: true, updatedAt: eventTime };

  if (isDeepStrictEqual(stored.payload, currentPayload)) {
    return { changed: false, updatedAt: stored.updatedAt };
  }

  const justAfterStored = stored.updatedAt.plus({ milliseconds: 1 });

  return {
    changed: true,
    updatedAt: eventTime > justAfterStored ? eventTime : justAfterStored,
  };
}

export function khenEtfiUpdatedAtText(updatedAt: DateTime): string {
  return updatedAt.toUTC().toISO() as string;
}
