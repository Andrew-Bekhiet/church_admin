import assert from "node:assert/strict";
import { beforeEach, describe, it } from "node:test";
import { deleteMyAccount } from "../../src/auth/delete_my_account";
import { seedCallerHolding, storedUserOf } from "../support/account_seeds";
import { answerToApp, errorAnswer } from "../support/callables";
import { FakeFirebaseAuth } from "../support/fake_firebase";
import { whileHasuraFails, whileHasuraIsUnreachable, whileHasuraRefusesEverything } from "../support/faulty_hasura";

const COULD_NOT_DELETE = errorAnswer("INTERNAL", "Error deleting user");

describe("deleteMyAccount", () => {
  let firebaseAuth: FakeFirebaseAuth;

  beforeEach(() => {
    firebaseAuth = new FakeFirebaseAuth();
  });

  it("deletes the Firebase account and keeps the user's row without its permissions", async () => {
    const caller = await seedCallerHolding("approved");
    firebaseAuth.seedAccount({ uid: caller.authId });

    assert.deepEqual(await answerToApp(deleteMyAccount, null, caller), { result: { success: true } });

    const user = await storedUserOf(caller.uid);
    assert.equal(user?.authId, null);
    assert.deepEqual(user?.permissions, []);
    assert.equal(firebaseAuth.accountOf(caller.authId), undefined);
  });

  it("deletes the Firebase account of somebody without a user", async () => {
    const { uid: authId } = firebaseAuth.seedAccount();

    assert.deepEqual(await answerToApp(deleteMyAccount, null, { authId }), { result: { success: true } });
    assert.equal(firebaseAuth.accountOf(authId), undefined);
  });

  it("answers internal and keeps the account and the user when Hasura fails", async () => {
    const caller = await seedCallerHolding("approved");
    firebaseAuth.seedAccount({ uid: caller.authId });
    const deleteAccount = () => answerToApp(deleteMyAccount, null, caller);

    assert.deepEqual(await whileHasuraIsUnreachable(deleteAccount), COULD_NOT_DELETE);
    assert.deepEqual(await whileHasuraRefusesEverything(deleteAccount), COULD_NOT_DELETE);
    assert.deepEqual(await whileHasuraFails({ releaseUserAccount: "refused" }, deleteAccount), COULD_NOT_DELETE);

    assert.equal((await storedUserOf(caller.uid))?.authId, caller.authId);
    assert.ok(firebaseAuth.accountOf(caller.authId));
  });
});
