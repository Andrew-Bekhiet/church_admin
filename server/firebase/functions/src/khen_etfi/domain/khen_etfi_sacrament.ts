import { z } from "zod";

const MAX_SACRAMENT_DATES_PER_CALL = 500;

export type KhenEtfiSacramentKind = "confession" | "communion";

export interface KhenEtfiSacramentDate {
  kind: KhenEtfiSacramentKind;
  date: string;
}

export const sacramentHistorySourceRow = z.object({
  person_id: z.string(),
  day_id: z.iso.date(),
  recorded_by: z.string(),
});

export function sacramentDatesInCallSizedBatches(
  dates: KhenEtfiSacramentDate[],
): KhenEtfiSacramentDate[][] {
  const batches: KhenEtfiSacramentDate[][] = [];

  for (let start = 0; start < dates.length; start += MAX_SACRAMENT_DATES_PER_CALL) {
    batches.push(dates.slice(start, start + MAX_SACRAMENT_DATES_PER_CALL));
  }

  return batches;
}
