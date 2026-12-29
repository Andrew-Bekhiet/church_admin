import assert from "node:assert/strict";
import { beforeEach, describe, it } from "vitest";
import { getAppDownloadLink } from "../../src/app_download/get_app_download_link";
import { seedCallerHolding } from "../support/account_seeds";
import { answerToApp, Caller, errorAnswer } from "../support/callables";
import { FakeFirebaseAuth, FakeStorage } from "../support/fake_firebase";

const INTERNAL = errorAnswer("INTERNAL", "INTERNAL");

describe("getAppDownloadLink", () => {
  let firebaseAuth: FakeFirebaseAuth;
  let storage: FakeStorage;
  let approved: Caller;

  beforeEach(async () => {
    firebaseAuth = new FakeFirebaseAuth();
    storage = new FakeStorage();
    approved = await signedInCallerHolding("approved");
  });

  async function signedInCallerHolding(...permissions: string[]): Promise<Caller> {
    const caller = await seedCallerHolding(...permissions);
    firebaseAuth.seedAccount({ uid: caller.authId });

    return caller;
  }

  function release(...names: string[]): void {
    names.forEach((name) => storage.put(name, Buffer.from("five!")));
  }

  it("signs the newest Android release, comparing versions by number on every page", async () => {
    release(
      "app-release-v2.9.9.apk",
      "app-release-v2.24.1.apk",
      "app-release-v2.24.0.apk",
      "app-release-v1.99.99.apk",
      "app-release-v3.0.0.ipa",
      "app-release-vnext.apk",
    );

    assert.deepEqual(await answerToApp(getAppDownloadLink, {}, approved), {
      result: "signed-read:app-release-v2.24.1.apk",
    });
    const [{ expires, ...request }] = storage.signedUrlRequests;
    assert.ok(expires);
    assert.deepEqual(request, {
      path: "app-release-v2.24.1.apk",
      queryParams: {
        "content-length": "5",
        "response-content-type": "type of app-release-v2.24.1.apk",
      },
      version: "v4",
      action: "read",
      promptSaveAs: "church-admin-v2.24.1.apk",
    });
  });

  it("signs the newest iOS release for an iPhone", async () => {
    release("app-release-v2.24.1.apk", "app-release-v2.23.0.ipa");

    assert.deepEqual(await answerToApp(getAppDownloadLink, { platform: "ios" }, approved), {
      result: "signed-read:app-release-v2.23.0.ipa",
    });
  });

  it("answers internal when there is no release, and when the app sends nothing", async () => {
    assert.deepEqual(await answerToApp(getAppDownloadLink, { platform: "ios" }, approved), INTERNAL);
    assert.deepEqual(await answerToApp(getAppDownloadLink, null, approved), INTERNAL);
  });

  it("refuses another platform, but tells a caller who is not approved only that", async () => {
    const pending = await signedInCallerHolding();
    const download = (caller: Caller) => answerToApp(getAppDownloadLink, { platform: "web" }, caller);

    assert.deepEqual(await download(approved), errorAnswer("INVALID_ARGUMENT", "invalid platform"));
    assert.deepEqual(await download(pending), errorAnswer("UNAUTHENTICATED", "unauthenticated"));
  });
});
