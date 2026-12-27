import assert from "node:assert/strict";
import { beforeEach, describe, it } from "vitest";
import { applyInvitationCode } from "../../src/auth/apply_invitation_code";
import { seedInvitationOf, seedUser, storedUserOf } from "../support/account_seeds";
import { answerToApp, errorAnswer } from "../support/callables";
import { FakeFirebaseAuth, fakeInvitationAttempts } from "../support/fake_firebase";
import { whileHasuraIsUnreachable, whileHasuraRefusesEverything } from "../support/faulty_hasura";

const NOT_FOUND = errorAnswer("NOT_FOUND", "not-found");

describe("applyInvitationCode", () => {
  let firebaseAuth: FakeFirebaseAuth;

  beforeEach(() => {
    firebaseAuth = new FakeFirebaseAuth();
    fakeInvitationAttempts();
  });

  it("claims the invited user, verifies the email and gives the account the user's claims", async () => {
    const { uid: authId, email } = firebaseAuth.seedAccount({ emailVerified: false });
    const uid = await seedUser({ email });
    const code = await seedInvitationOf(uid);

    const answer = await answerToApp(applyInvitationCode, { code: code.toLowerCase() }, { authId });

    assert.deepEqual(answer, { result: undefined });
    assert.equal((await storedUserOf(uid))?.authId, authId);
    assert.equal(firebaseAuth.accountOf(authId)?.emailVerified, true);
    assert.equal(firebaseAuth.accountOf(authId)?.customClaims?.["x-hasura-user-id"], uid);
  });

  it("answers not-found to a code nobody was given", async () => {
    const { uid: authId } = firebaseAuth.seedAccount();

    assert.deepEqual(
      await answerToApp(applyInvitationCode, { code: "AAAA-BBBB-CCCC" }, { authId }),
      NOT_FOUND,
    );
  });

  it("answers not-found and leaves the invitation claimable when Hasura fails", async () => {
    const { uid: authId, email } = firebaseAuth.seedAccount();
    const uid = await seedUser({ email });
    const code = await seedInvitationOf(uid);
    const apply = () => answerToApp(applyInvitationCode, { code }, { authId });

    assert.deepEqual(await whileHasuraIsUnreachable(apply), NOT_FOUND);
    assert.deepEqual(await whileHasuraRefusesEverything(apply), NOT_FOUND);
    assert.equal((await storedUserOf(uid))?.authId, null);

    assert.deepEqual(await apply(), { result: undefined });
  });

  it("answers not-found to an account without an email", async () => {
    const { uid: authId } = firebaseAuth.seedAccount({ email: undefined });

    assert.deepEqual(
      await answerToApp(applyInvitationCode, { code: "AAAA-BBBB-CCCC" }, { authId }),
      NOT_FOUND,
    );
  });

  it("refuses what is no invitation code, and counts it as an attempt", async () => {
    const { uid: authId } = firebaseAuth.seedAccount();
    const apply = () => answerToApp(applyInvitationCode, { code: "AAAA" }, { authId });

    for (let attempt = 1; attempt <= 6; attempt++) {
      const { error } = await apply() as { error: Record<string, unknown> };
      assert.deepEqual([error.status, error.message], ["INVALID_ARGUMENT", "Invalid request data"]);
      assert.ok(Array.isArray(error.details) && error.details.length > 0);
    }

    assert.deepEqual(await apply(), errorAnswer("RESOURCE_EXHAUSTED", "Invitation-code attempt limit exceeded"));
  });

  it("answers resource-exhausted after six attempts", async () => {
    const { uid: authId } = firebaseAuth.seedAccount();
    const apply = () => answerToApp(applyInvitationCode, { code: "AAAA-BBBB-CCCC" }, { authId });
    for (let attempt = 1; attempt <= 6; attempt++) await apply();

    assert.deepEqual(
      await apply(),
      errorAnswer("RESOURCE_EXHAUSTED", "Invitation-code attempt limit exceeded"),
    );
  });
});
