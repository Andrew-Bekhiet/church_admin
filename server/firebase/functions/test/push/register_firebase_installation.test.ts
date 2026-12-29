import assert from "node:assert/strict";
import { beforeEach, describe, it } from "vitest";
import { registerFirebaseInstallation } from "../../src/push/register_firebase_installation";
import { seedCallerHolding } from "../support/account_seeds";
import { answerToApp, errorAnswer } from "../support/callables";
import { FakeFirebaseAuth } from "../support/fake_firebase";
import { whileHasuraFails } from "../support/faulty_hasura";
import { newPushToken, ownersOfInstallationId } from "../support/local_hasura";

const CLAIM_INSTALLATION = "tryClaimFirebaseInstallationFromOlderSessionsReplacingRegistrationTokens";
const earlierSession = new Date("2026-12-24T10:00:00Z");
const laterSession = new Date("2026-12-24T11:00:00Z");

describe("registerFirebaseInstallation", () => {
  let firebaseAuth: FakeFirebaseAuth;

  beforeEach(() => {
    firebaseAuth = new FakeFirebaseAuth();
  });

  async function signedInCaller() {
    const caller = await seedCallerHolding("approved");
    firebaseAuth.seedAccount({ uid: caller.authId });

    return caller;
  }

  it("gives the installation to the caller and answers nothing", async () => {
    const caller = await signedInCaller();
    const installationId = newPushToken();

    assert.deepEqual(
      await answerToApp(registerFirebaseInstallation, { installationId }, caller),
      { result: undefined },
    );
    assert.deepEqual(await ownersOfInstallationId(installationId), [caller.uid]);
  });

  it("answers nothing and changes nothing for a session older than the owner's", async () => {
    const [owner, stale] = [await signedInCaller(), await signedInCaller()];
    const installationId = newPushToken();
    await answerToApp(registerFirebaseInstallation, { installationId }, { ...owner, signedInAt: laterSession });

    assert.deepEqual(
      await answerToApp(registerFirebaseInstallation, { installationId }, { ...stale, signedInAt: earlierSession }),
      { result: undefined },
    );
    assert.deepEqual(await ownersOfInstallationId(installationId), [owner.uid]);
  });

  it("answers internal when Hasura does not store the installation", async () => {
    const caller = await signedInCaller();

    for (const fault of ["unreachable", "refused"] as const) {
      assert.deepEqual(
        await whileHasuraFails(
          { [CLAIM_INSTALLATION]: fault },
          () => answerToApp(registerFirebaseInstallation, { installationId: newPushToken() }, caller),
        ),
        errorAnswer("INTERNAL", "installation-registration-failed"),
      );
    }
  });
});
