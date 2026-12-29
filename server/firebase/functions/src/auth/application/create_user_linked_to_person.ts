import { randomUUID } from "node:crypto";
import { Refusal } from "../../platform/pure/refusal";
import { deleteUserByUid, insertUserWithPermissionsAndAdminOn } from "../data/created_users";
import { CallerGrants } from "../domain/caller_grants";
import { assertCallerHoldsPermissions, assertCallerManagesScopes } from "../domain/caller_manages_scopes";
import { CreateUserRequest } from "../domain/create_user_request";

export async function createUserLinkedToPerson(
  { name, email, permissions, adminOn, person, invitation }: CreateUserRequest,
  caller: CallerGrants,
): Promise<{ uid: string }> {
  assertCallerHoldsPermissions(caller.permissions, permissions);

  if (!caller.permissions.includes("manageAllUsers")) {
    assertCallerManagesScopes(caller.adminOn, adminOn);
  }

  let createdUid: string | null = null;

  try {
    const { uid, personLinked } = await insertUserWithPermissionsAndAdminOn({
      uid: randomUUID(),
      name,
      email: email ?? null,
      permissions,
      adminOn,
      createdBy: caller.uid,
      newPerson: person.kind === "new" ? { name: person.name, gender: person.gender } : null,
      existingPersonId: person.kind === "existing" ? person.id : null,
      invitationExpiresAt: invitation?.expiresAt ?? null,
    });
    createdUid = uid;

    if (personLinked) return { uid };

    await deleteUserByUid(uid);
  } catch (e) {
    throw await refusalAfterFailedCreation(e, { createdUid, callerUid: caller.uid });
  }

  console.error(
    "Person already linked to a user",
    person.kind === "existing" ? person.id : null,
    caller.uid,
  );
  throw new Refusal("already-exists", "user/person-already-linked");
}

async function refusalAfterFailedCreation(
  error: unknown,
  { createdUid, callerUid }: { createdUid: string | null; callerUid: string },
): Promise<Refusal> {
  const message = error instanceof Error ? error.message : JSON.stringify(error);

  if (message.includes("users_data_email_key")) {
    console.error("Email already taken", callerUid, error);

    return new Refusal("already-exists", "user/email-taken");
  }

  if (message.includes("users_data_name_key")) {
    console.error("Name already taken", callerUid, error);

    return new Refusal("already-exists", "user/name-taken");
  }

  if (createdUid) {
    await deleteUserByUid(createdUid).catch((cleanupError) =>
      console.error("Could not delete half-created user", createdUid, cleanupError)
    );
  }

  console.error("Could not create user", callerUid, error);

  return new Refusal("internal", "internal");
}
