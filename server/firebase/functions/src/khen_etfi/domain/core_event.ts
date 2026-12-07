import { z } from "zod";

export type CoreEvent = z.infer<typeof coreEvent>;

export const coreEvent = z.object({
  id: z.string().min(1),
  type: z.string().min(1),
  occurred_at: z.iso.datetime({ offset: true }),
  data: z.record(z.string(), z.unknown()),
});

export type CoreEventOutcome = "applied" | "recorded" | "already_recorded" | "ignored" | "malformed";
