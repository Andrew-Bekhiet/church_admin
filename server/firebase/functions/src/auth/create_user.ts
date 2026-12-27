import { https } from "firebase-functions/v2";
import { AuthData } from "firebase-functions/v2/tasks";
import { randomUUID } from "node:crypto";
import * as z from "zod";
import { assertUserEmailVerified } from "../platform/callables/assert_caller";
import { nullIfHasuraFails } from "../platform/hasura/null_if_hasura_fails";
import { hasuraAdminSecret } from "../platform/secrets";
import { CallerGrants, getCallerGrants } from "./data/callers";
import { deleteUserByUid, insertUserWithPermissionsAndAdminOn } from "./data/created_users";
import {
  AdminOnInput,
  assertCallerHoldsPermissions,
  assertCallerManagesScopes,
} from "./domain/caller_manages_scopes";

const PersonInput = z.discriminatedUnion("kind", [
  z.object({ kind: z.literal("existing"), id: z.uuid() }),
  z.object({
    kind: z.literal("new"),
    name: z.string().trim().min(1),
    gender: z.boolean(),
  }),
]);

const CreateUserRequest = z.object({
  name: z.string().trim().min(1),
  email: z.string().trim().toLowerCase().pipe(z.email()).nullish(),
  permissions: z.array(z.string()),
  adminOn: z.array(AdminOnInput),
  person: PersonInput,
  invitation: z.object({ expiresAt: z.iso.datetime() }).nullish(),
});

function constraintViolationColumn(error: unknown): string | null {
  const message = error instanceof Error
    ? error.message
    : JSON.stringify(error);

  if (message.includes("users_data_email_key")) return "email";
  if (message.includes("users_data_name_key")) return "name";

  return null;
}

export const createUser = https.onCall<z.infer<typeof CreateUserRequest>>(
  { secrets: [hasuraAdminSecret] },
  async (request) => {
    const caller = await assertUserCanOnboard(request.auth);

    const requestData = CreateUserRequest.safeParse(request.data);
    if (!requestData.success) {
      throw new https.HttpsError(
        "invalid-argument",
        "Invalid request data",
        requestData.error.issues,
      );
    }

    assertCallerHoldsPermissions(caller.permissions, requestData.data.permissions);

    if (!caller.permissions.includes("manageAllUsers")) {
      assertCallerManagesScopes(caller.adminOn, requestData.data.adminOn);
    }

    const { person, invitation } = requestData.data;

    const uid = randomUUID();
    let createdUid: string | null = null;

    try {
      const created = await insertUserWithPermissionsAndAdminOn({
        uid,
        name: requestData.data.name,
        email: requestData.data.email ?? null,
        permissions: requestData.data.permissions,
        adminOn: requestData.data.adminOn,
        createdBy: caller.uid,
        newPerson: person.kind === "new"
          ? { name: person.name, gender: person.gender }
          : null,
        existingPersonId: person.kind === "existing" ? person.id : null,
        invitationExpiresAt: invitation?.expiresAt ?? null,
      });
      createdUid = created.uid;

      if (!created.personLinked) {
        await deleteUserByUid(created.uid);
        console.error(
          "Person already linked to a user",
          person.kind === "existing" ? person.id : null,
          caller.uid,
        );
        throw new https.HttpsError(
          "already-exists",
          "user/person-already-linked",
        );
      }

      return { uid: created.uid };
    } catch (e) {
      if (e instanceof https.HttpsError) throw e;

      const column = constraintViolationColumn(e);
      if (column === "email") {
        console.error("Email already taken", caller.uid, e);
        throw new https.HttpsError("already-exists", "user/email-taken");
      }
      if (column === "name") {
        console.error("Name already taken", caller.uid, e);
        throw new https.HttpsError("already-exists", "user/name-taken");
      }

      if (createdUid) {
        await deleteUserByUid(createdUid).catch((cleanupError) =>
          console.error("Could not delete half-created user", createdUid, cleanupError)
        );
      }

      console.error("Could not create user", caller.uid, e);
      throw new https.HttpsError("internal", "internal");
    }
  },
);

async function assertUserCanOnboard(
  authData: AuthData | undefined,
): Promise<CallerGrants> {
  const authUser = await assertUserEmailVerified(authData);
  const caller = await nullIfHasuraFails(getCallerGrants(authUser.uid));

  if (
    !caller?.permissions.includes("approved") ||
    (!caller.permissions.includes("manageAllUsers") &&
      !caller.permissions.includes("onboardUsers"))
  ) {
    console.error("User cannot onboard accounts", authUser.uid);
    throw new https.HttpsError("permission-denied", "permission-denied");
  }

  return caller;
}
