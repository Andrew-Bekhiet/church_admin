import { z } from "zod";

const CORE_NAME_MAX_LENGTH = 200;
const CORE_LOWEST_STUDY_YEAR = 0;
const CORE_HIGHEST_STUDY_YEAR = 30;
const CORE_MAX_SACRAMENT_DATES_PER_CALL = 500;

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
const servantPermission = z.enum(["view", "set_rule", "follow_servants"]);

export const coreSacramentDates = z.object({
  sacraments: z.array(z.object({
    kind: z.enum(["confession", "communion"]),
    date: z.iso.date(),
  })).min(1).max(CORE_MAX_SACRAMENT_DATES_PER_CALL),
});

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
  [
    "users",
    {
      refFieldOfAnswer: "uid",
      schema: z.object({
        person_ref: z.string(),
        state: z.enum(["approved", "pending", "disabled"]),
        email: z.string().optional(),
        admin: z.boolean().optional(),
        ...recordChange,
      }),
    },
  ],
  [
    "assignments",
    {
      refFieldOfAnswer: "ref",
      schema: z.discriminatedUnion("kind", [
        z.object({
          kind: z.literal("membership"),
          person_ref: z.string(),
          cohort_ref: z.string(),
          ...recordChange,
        }),
        z.object({
          kind: z.literal("servant"),
          person_ref: z.string(),
          cohort_ref: z.string(),
          scope: z.object({
            gender: z.enum(["male", "female"]).nullable(),
            study_year: coreStudyYear,
          }),
          permissions: z.array(servantPermission),
          ...recordChange,
        }),
        z.object({
          kind: z.literal("priest"),
          person_ref: z.string(),
          cohort_ref: z.never().optional(),
          ...recordChange,
        }),
      ]),
    },
  ],
]);
