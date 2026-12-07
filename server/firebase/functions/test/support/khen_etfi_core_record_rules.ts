import { z } from "zod";

const CORE_NAME_MAX_LENGTH = 200;
const CORE_LOWEST_STUDY_YEAR = 0;
const CORE_HIGHEST_STUDY_YEAR = 30;

export interface CoreRecordChange {
  updated_at: string;
  deleted?: boolean;
}

export interface CoreRecordRule {
  schema: z.ZodType<CoreRecordChange>;
  refFieldOfAnswer: string;
}

const coreName = z.string().max(CORE_NAME_MAX_LENGTH);
const coreStudyYear = z.number().int()
  .min(CORE_LOWEST_STUDY_YEAR)
  .max(CORE_HIGHEST_STUDY_YEAR)
  .nullable();
const recordChange = {
  deleted: z.boolean().optional(),
  updated_at: z.iso.datetime(),
};
const phoneList = z.array(z.string()).optional();

export const CORE_RECORD_RULES_BY_COLLECTION: ReadonlyMap<string, CoreRecordRule> = new Map([
  [
    "cohorts",
    {
      refFieldOfAnswer: "ref",
      schema: z.object({
        name: coreName,
        kind: z.enum(["service", "class", "group"]),
        parent_ref: z.string().nullable().optional(),
        study_year: coreStudyYear.optional(),
        ...recordChange,
      }),
    },
  ],
  [
    "people",
    {
      refFieldOfAnswer: "person_ref",
      schema: z.object({
        name: coreName,
        gender: z.enum(["male", "female"]).nullable().optional(),
        birth_date: z.iso.date().nullable().optional(),
        study_year: coreStudyYear.optional(),
        family_ref: z.string().nullable().optional(),
        phones: z.object({
          self: phoneList,
          father: phoneList,
          mother: phoneList,
        }).optional(),
        address: z.unknown().optional(),
        ...recordChange,
      }),
    },
  ],
]);
