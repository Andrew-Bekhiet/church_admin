import * as z from "zod";

const idsOfRequest = z.array(z.uuid()).default([]);

export const exportSelection = z
  .object({
    areasIds: idsOfRequest,
    servicesIds: idsOfRequest,
    classesIds: idsOfRequest,
    groupsIds: idsOfRequest,
  })
  .refine(
    (selection) => Object.values(selection).some((ids) => ids.length > 0),
    {
      message:
        "At least one of areasIds, servicesIds, classesIds, groupsIds must be provided",
    },
  );

export type ExportSelection = z.infer<typeof exportSelection>;
