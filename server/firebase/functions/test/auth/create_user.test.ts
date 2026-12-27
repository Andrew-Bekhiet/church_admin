import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { beforeEach, describe, it } from "vitest";
import { createUser } from "../../src/auth/create_user";
import { seedCallerHolding, seedUser, storedUserOf } from "../support/account_seeds";
import { answerToApp, errorAnswer } from "../support/callables";
import { FakeFirebaseAuth } from "../support/fake_firebase";
import { whileHasuraFails, whileHasuraIsUnreachable, whileHasuraRefusesEverything } from "../support/faulty_hasura";
import { runSql, seedFamily, seedPerson, seedService } from "../support/local_hasura";

const MANAGER_OF_ALL_USERS = ["approved", "readAllData", "writeAllData", "manageAllUsers"];
const PERMISSION_DENIED = errorAnswer("PERMISSION_DENIED", "permission-denied");

describe("createUser", () => {
  let firebaseAuth: FakeFirebaseAuth;

  beforeEach(() => {
    firebaseAuth = new FakeFirebaseAuth();
  });

  async function signedInCallerHolding(...permissions: string[]) {
    const caller = await seedCallerHolding(...permissions);
    firebaseAuth.seedAccount({ uid: caller.authId });

    return caller;
  }

  function signedInManagerOfAllUsers() {
    return signedInCallerHolding(...MANAGER_OF_ALL_USERS);
  }

  it("lets a manager of all users create a user with a new person and an invitation", async () => {
    const caller = await signedInManagerOfAllUsers();
    const request = newUserRequest({
      permissions: ["approved"],
      invitation: { expiresAt: new Date(Date.now() + 24 * 60 * 60 * 1000).toISOString() },
    });

    const uid = uidIn(await answerToApp(createUser, request, caller));

    assert.deepEqual(await storedUserOf(uid), {
      authId: null,
      name: request.name,
      email: request.email,
      permissions: ["approved"],
      personName: request.name,
    });
    assert.deepEqual(
      await runSql(`select created_by::text from auth.invitations where user_uid = '${uid}';`),
      [[caller.uid]],
    );
  });

  it("links the person it is given", async () => {
    const caller = await signedInManagerOfAllUsers();
    const personName = `Marina ${randomUUID()}`;
    const personId = await seedPerson({ name: personName, familyId: await seedFamily() });

    const uid = uidIn(await answerToApp(
      createUser,
      newUserRequest({ person: { kind: "existing", id: personId } }),
      caller,
    ));

    assert.equal((await storedUserOf(uid))?.personName, personName);
  });

  it("lets a caller who onboards users create one inside a scope whose users the caller manages", async () => {
    const caller = await signedInCallerHolding("approved", "onboardUsers");
    const serviceId = await seedService();
    await runSql(
      `insert into auth.users_admin_on (uid, admin_on_service, service_allow_edit, service_admin_on_users)
       values ('${caller.uid}', '${serviceId}', true, true);`,
    );

    const uid = uidIn(await answerToApp(
      createUser,
      newUserRequest({ adminOn: [{ adminOnService: serviceId }] }),
      caller,
    ));

    assert.deepEqual(
      await runSql(`select admin_on_service::text from auth.users_admin_on where uid = '${uid}';`),
      [[serviceId]],
    );
  });

  it("refuses a scope whose users the caller does not manage", async () => {
    const caller = await signedInCallerHolding("approved", "onboardUsers");

    assert.deepEqual(
      await answerToApp(
        createUser,
        newUserRequest({ adminOn: [{ adminOnService: await seedService() }] }),
        caller,
      ),
      errorAnswer("PERMISSION_DENIED", "invitation/scope-not-manageable"),
    );
  });

  it("asks a caller who only onboards users for a scope", async () => {
    const caller = await signedInCallerHolding("approved", "onboardUsers");

    assert.deepEqual(
      await answerToApp(createUser, newUserRequest({ adminOn: [] }), caller),
      errorAnswer("FAILED_PRECONDITION", "invitation/scope-required"),
    );
  });

  it("refuses a request it cannot read, after checking who sends it", async () => {
    const [caller, stranger] = [await signedInManagerOfAllUsers(), await signedInCallerHolding()];
    const request = newUserRequest({ email: "no email" });

    const { error } = await answerToApp(createUser, request, caller) as { error: Record<string, unknown> };
    assert.deepEqual([error.status, error.message], ["INVALID_ARGUMENT", "Invalid request data"]);
    assert.ok(Array.isArray(error.details) && error.details.length > 0);
    assert.deepEqual(await answerToApp(createUser, request, stranger), PERMISSION_DENIED);
  });

  it("refuses to grant a permission the caller lacks", async () => {
    const caller = await signedInManagerOfAllUsers();

    assert.deepEqual(
      await answerToApp(createUser, newUserRequest({ permissions: ["exportData"] }), caller),
      errorAnswer("PERMISSION_DENIED", "user/permission-not-grantable"),
    );
  });

  it("refuses a caller who is not approved or may not onboard users", async () => {
    for (const permissions of [["readAllData", "writeAllData", "manageAllUsers"], ["approved"], []]) {
      const caller = await signedInCallerHolding(...permissions);

      assert.deepEqual(await answerToApp(createUser, newUserRequest(), caller), PERMISSION_DENIED);
    }
  });

  it("refuses a caller Church Admin has no user for", async () => {
    const { uid } = firebaseAuth.seedAccount();

    assert.deepEqual(await answerToApp(createUser, newUserRequest(), { authId: uid }), PERMISSION_DENIED);
  });

  it("says which of the email, the name or the person is taken", async () => {
    const caller = await signedInManagerOfAllUsers();
    const takenUid = await seedUser();
    const takenName = `user ${await seedUser()}`;
    const linkedPersonId = await seedPerson({ familyId: await seedFamily() });
    await runSql(`update public.persons set uid = '${takenUid}' where id = '${linkedPersonId}';`);
    const newUserName = `user ${randomUUID()}`;

    assert.deepEqual(
      await answerToApp(createUser, newUserRequest({ email: `${takenUid}@test.local` }), caller),
      errorAnswer("ALREADY_EXISTS", "user/email-taken"),
    );
    assert.deepEqual(
      await answerToApp(
        createUser,
        newUserRequest({ name: takenName, person: { kind: "new", name: takenName, gender: true } }),
        caller,
      ),
      errorAnswer("ALREADY_EXISTS", "user/name-taken"),
    );
    assert.deepEqual(
      await answerToApp(
        createUser,
        newUserRequest({ name: newUserName, person: { kind: "existing", id: linkedPersonId } }),
        caller,
      ),
      errorAnswer("ALREADY_EXISTS", "user/person-already-linked"),
    );
    assert.deepEqual(await runSql(`select uid from auth.users_data where name = '${newUserName}';`), []);
  });

  it("answers permission-denied when Hasura cannot say who the caller is", async () => {
    const caller = await signedInManagerOfAllUsers();
    const create = () => answerToApp(createUser, newUserRequest(), caller);

    assert.deepEqual(await whileHasuraIsUnreachable(create), PERMISSION_DENIED);
    assert.deepEqual(await whileHasuraRefusesEverything(create), PERMISSION_DENIED);
  });

  it("answers internal when Hasura does not store the user", async () => {
    const caller = await signedInManagerOfAllUsers();

    for (const fault of ["unreachable", "refused"] as const) {
      assert.deepEqual(
        await whileHasuraFails(
          { insertUserWithPermissionsAndAdminOn: fault },
          () => answerToApp(createUser, newUserRequest(), caller),
        ),
        errorAnswer("INTERNAL", "internal"),
      );
    }
  });
});

function newUserRequest(changes: Record<string, unknown> = {}) {
  const name = `new user ${randomUUID()}`;

  return {
    name,
    email: `${randomUUID()}@test.local`,
    permissions: [],
    adminOn: [],
    person: { kind: "new", name, gender: true },
    ...changes,
  };
}

function uidIn(answer: unknown): string {
  const uid = (answer as { result?: { uid: string } }).result?.uid;

  assert.ok(uid, `No user was created: ${JSON.stringify(answer)}`);

  return uid;
}
