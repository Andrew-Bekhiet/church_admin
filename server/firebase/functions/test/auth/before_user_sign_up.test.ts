import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { beforeEach, describe, it } from "vitest";
import { HttpsError } from "firebase-functions/v2/https";
import { beforeUserSignUp } from "../../src/auth/before_user_sign_up";
import { storedUserOf, uidOfAuthId } from "../support/account_seeds";
import { FakeFirebaseAuth } from "../support/fake_firebase";
import { whileHasuraFails, whileHasuraIsUnreachable, whileHasuraRefusesEverything } from "../support/faulty_hasura";
import { runSql } from "../support/local_hasura";

interface SigningUp {
  uid: string;
  email: string;
  displayName: string;
}

describe("beforeUserSignUp", () => {
  let firebaseAuth: FakeFirebaseAuth;

  beforeEach(() => {
    firebaseAuth = new FakeFirebaseAuth();
  });

  it("makes the first account ever an admin with every permission and a person of its own", async () => {
    const signingUp = newSigningUp();

    const answer = await signUp(signingUp);

    const uid = (await uidOfAuthId(signingUp.uid))!;
    assert.deepEqual(answer, {
      emailVerified: true,
      customClaims: {
        "x-hasura-user-id": uid,
        "x-hasura-default-role": "user",
        "x-hasura-allowed-roles": ["user"],
      },
    });
    assert.deepEqual(await storedUserOf(uid), {
      authId: signingUp.uid,
      name: signingUp.displayName,
      email: signingUp.email.toLowerCase(),
      permissions: await everyPermission(),
      personName: signingUp.displayName,
    });
  });

  it("leaves every later account without a user", async () => {
    firebaseAuth.seedAccount();
    const signingUp = newSigningUp();

    assert.equal(await signUp(signingUp), undefined);
    assert.equal(await uidOfAuthId(signingUp.uid), undefined);
  });

  it("refuses the sign-up with an unknown error when Hasura does not store the admin", async () => {
    const signingUp = newSigningUp();
    const refused = (e: unknown) => e instanceof HttpsError && e.code === "unknown" && e.message === "";

    await assert.rejects(whileHasuraIsUnreachable(() => signUp(signingUp)), refused);
    await assert.rejects(whileHasuraRefusesEverything(() => signUp(signingUp)), refused);
    assert.equal(await uidOfAuthId(signingUp.uid), undefined);
  });

  it("still signs the admin up when only the person could not be stored", async () => {
    const signingUp = newSigningUp();

    const answer = await whileHasuraFails({ createPerson: "refused" }, () => signUp(signingUp));

    assert.equal(answer?.customClaims?.["x-hasura-user-id"], await uidOfAuthId(signingUp.uid));
  });
});

function newSigningUp(): SigningUp {
  const uid = `auth-${randomUUID()}`;

  return { uid, email: `Admin.${uid}@Test.Local`, displayName: `Abouna ${uid}` };
}

async function signUp(signingUp: SigningUp) {
  const answer = await (beforeUserSignUp as unknown as { run(event: unknown): unknown }).run({ data: signingUp });

  return answer as { customClaims?: Record<string, unknown> } | undefined;
}

async function everyPermission(): Promise<string[]> {
  return (await runSql("select name from auth.permissions order by name;")).map(([name]) => name);
}
