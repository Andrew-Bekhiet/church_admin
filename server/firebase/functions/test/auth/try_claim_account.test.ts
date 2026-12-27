import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { ServerTemplate, getRemoteConfig } from "firebase-admin/remote-config";
import { afterEach, beforeEach, describe, it, vi } from "vitest";
import { tryClaimAccount } from "../../src/auth/try_claim_account";
import { seedUser, storedUserOf } from "../support/account_seeds";
import { answerToApp, errorAnswer } from "../support/callables";
import { FakeFirebaseAuth } from "../support/fake_firebase";
import { whileHasuraFails, whileHasuraIsUnreachable, whileHasuraRefusesEverything } from "../support/faulty_hasura";

const NOT_FOUND = errorAnswer("NOT_FOUND", "not-found");

describe("tryClaimAccount", () => {
  let firebaseAuth: FakeFirebaseAuth;

  beforeEach(() => {
    process.env.FUNCTIONS_EMULATOR = "true";
    firebaseAuth = new FakeFirebaseAuth();
  });

  afterEach(() => {
    delete process.env.FUNCTIONS_EMULATOR;
  });

  it("claims the user an admin prepared for the verified email, however its letters are written", async () => {
    const { uid: authId } = firebaseAuth.seedAccount();
    const email = `Prepared.${authId}@Test.Local`;
    firebaseAuth.seedAccount({ uid: authId, email });
    const uid = await seedUser({ email: email.toLowerCase(), permissions: ["approved"] });

    const answer = await answerToApp(tryClaimAccount, null, { authId });

    assert.deepEqual(answer, { result: undefined });
    assert.equal((await storedUserOf(uid))?.authId, authId);
    assert.deepEqual(firebaseAuth.accountOf(authId)?.customClaims, {
      "x-hasura-user-id": uid,
      "x-hasura-default-role": "user",
      "x-hasura-allowed-roles": ["user"],
    });
  });

  it("answers not-found when nobody prepared a user for the email", async () => {
    const { uid: authId } = firebaseAuth.seedAccount();

    assert.deepEqual(await answerToApp(tryClaimAccount, null, { authId }), NOT_FOUND);
  });

  it("answers not-found and leaves the user alone when another account claimed it", async () => {
    const { uid: authId, email } = firebaseAuth.seedAccount();
    const uid = await seedUser({ email, authId: `owner-${authId}` });

    assert.deepEqual(await answerToApp(tryClaimAccount, null, { authId }), NOT_FOUND);
    assert.equal((await storedUserOf(uid))?.authId, `owner-${authId}`);
  });

  it("answers aborted to an account that has a user already", async () => {
    const { uid: authId } = firebaseAuth.seedAccount();
    await seedUser({ authId });

    assert.deepEqual(
      await answerToApp(tryClaimAccount, null, { authId }),
      errorAnswer("ABORTED", "Account already exists for this user"),
    );
  });

  it("answers aborted to an account whose claims name a user already", async () => {
    const { uid: authId } = firebaseAuth.seedAccount({ customClaims: { "x-hasura-user-id": randomUUID() } });

    assert.deepEqual(
      await answerToApp(tryClaimAccount, null, { authId }),
      errorAnswer("ABORTED", "Account already exists for this user"),
    );
  });

  it("answers not-found to an account without an email", async () => {
    const { uid: authId } = firebaseAuth.seedAccount({ email: undefined });

    assert.deepEqual(await answerToApp(tryClaimAccount, null, { authId }), NOT_FOUND);
  });

  it("answers not-found while claiming by email is off, and when nobody can say whether it is", async () => {
    delete process.env.FUNCTIONS_EMULATOR;
    const { uid: authId, email } = firebaseAuth.seedAccount();
    const uid = await seedUser({ email });
    const readTemplate = vi.spyOn(getRemoteConfig(), "getServerTemplate");
    const claim = () => answerToApp(tryClaimAccount, null, { authId });

    readTemplate.mockResolvedValue(templateWithClaimingByEmail(false));
    assert.deepEqual(await claim(), NOT_FOUND);
    readTemplate.mockRejectedValue(new Error("unreachable"));
    assert.deepEqual(await claim(), NOT_FOUND);
    assert.equal((await storedUserOf(uid))?.authId, null);

    readTemplate.mockResolvedValue(templateWithClaimingByEmail(true));
    assert.deepEqual(await claim(), { result: undefined });
  });

  it("answers unauthenticated until the email is verified", async () => {
    const { uid: authId } = firebaseAuth.seedAccount({ emailVerified: false });

    assert.deepEqual(
      await answerToApp(tryClaimAccount, null, { authId }),
      errorAnswer("UNAUTHENTICATED", "unauthenticated"),
    );
  });

  it("answers not-found and stays claimable when Hasura fails", async () => {
    const { uid: authId, email } = firebaseAuth.seedAccount();
    const uid = await seedUser({ email });
    const claim = () => answerToApp(tryClaimAccount, null, { authId });

    assert.deepEqual(await whileHasuraIsUnreachable(claim), NOT_FOUND);
    assert.deepEqual(await whileHasuraRefusesEverything(claim), NOT_FOUND);
    assert.deepEqual(await whileHasuraFails({ linkAuthAccount: "unreachable" }, claim), NOT_FOUND);
    assert.deepEqual(await whileHasuraFails({ linkAuthAccount: "refused" }, claim), NOT_FOUND);
    assert.equal((await storedUserOf(uid))?.authId, null);
    assert.equal(firebaseAuth.accountOf(authId)?.customClaims, undefined);

    assert.deepEqual(await claim(), { result: undefined });
  });
});

function templateWithClaimingByEmail(enabled: boolean): ServerTemplate {
  return {
    evaluate: () => ({ getBoolean: (key: string) => key === "enableAccountClaimingByEmail" && enabled }),
  } as unknown as ServerTemplate;
}
