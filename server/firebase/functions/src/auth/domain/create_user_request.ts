import * as z from "zod";
import { AdminOnInput } from "./caller_manages_scopes";

const PersonInput = z.discriminatedUnion("kind", [
  z.object({ kind: z.literal("existing"), id: z.uuid() }),
  z.object({
    kind: z.literal("new"),
    name: z.string().trim().min(1),
    gender: z.boolean(),
  }),
]);

export const createUserRequest = z.object({
  name: z.string().trim().min(1),
  email: z.string().trim().toLowerCase().pipe(z.email()).nullish(),
  permissions: z.array(z.string()),
  adminOn: z.array(AdminOnInput),
  person: PersonInput,
  invitation: z.object({ expiresAt: z.iso.datetime() }).nullish(),
});

export type CreateUserRequest = z.infer<typeof createUserRequest>;
