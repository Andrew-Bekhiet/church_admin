import { storageBucket } from "firebase-functions/params";
import assert from "node:assert/strict";
import { inspect } from "node:util";
import { http } from "msw/http";
import { passthrough } from "msw/utils/passthrough";
import { afterEach, beforeEach, describe, it, vi } from "vitest";
import { getUidOfAuthId } from "../../../src/auth/data/accounts";
import { nullIfHasuraFails } from "../../../src/platform/hasura/null_if_hasura_fails";
import { onPhotoUploaded } from "../../../src/photos/on_photo_uploaded";
import { whileHasuraFails } from "../../support/faulty_hasura";
import { network } from "../../support/network";

const ADMIN_SECRET = "admin-secret-of-the-failed-requests-test";
const PHOTO_OWNER_ID = "00000000-0000-4000-8000-000000000001";
const ADDRESS_NOBODY_LISTENS_ON = "http://127.0.0.1:9/v1/graphql";

function everythingIn(value: unknown): string {
  return inspect(value, { depth: Infinity, showHidden: true, maxStringLength: Infinity });
}

describe("a failed Hasura request", () => {
  const originalServer = process.env.HASURA_SERVER;
  const originalSecret = process.env.HASURA_ADMIN_SECRET;
  let logged: unknown[][];

  beforeEach(() => {
    process.env.HASURA_ADMIN_SECRET = ADMIN_SECRET;
    logged = [];
    vi.spyOn(console, "error").mockImplementation((...values: unknown[]) => logged.push(values));
  });

  afterEach(() => {
    vi.restoreAllMocks();
    restoreEnvironmentVariable("HASURA_SERVER", originalServer);
    restoreEnvironmentVariable("HASURA_ADMIN_SECRET", originalSecret);
  });

  it("logs the operation and the status without the admin secret when it falls back", async () => {
    const uid = await whileHasuraFails(
      { getUidOfAuthId: "answered 500" },
      () => nullIfHasuraFails(getUidOfAuthId("some-auth-id")),
    );

    assert.equal(uid, null);
    const log = everythingIn(logged);
    assert.match(log, /getUidOfAuthId.*500/);
    assert.equal(log.includes(ADMIN_SECRET), false);
  });

  it("logs and throws without the admin secret when it rethrows", async () => {
    const thrown = await whileHasuraFails({ updatePhotoTime: "answered 500" }, () => uploadPhotoOf(PHOTO_OWNER_ID))
      .then(() => assert.fail("expected a failure"), (e: unknown) => e);

    assert.match(everythingIn(logged), /updatePhotoTime.*500/);
    assert.equal(everythingIn([logged, thrown]).includes(ADMIN_SECRET), false);
  });

  it("throws the connection failure without the admin secret when Hasura cannot be reached", async () => {
    network.use(http.post(ADDRESS_NOBODY_LISTENS_ON, () => passthrough()));
    process.env.HASURA_SERVER = ADDRESS_NOBODY_LISTENS_ON;

    const thrown = await getUidOfAuthId("some-auth-id")
      .then(() => assert.fail("expected a failure"), (e: unknown) => e);

    assert.match(everythingIn(thrown), /getUidOfAuthId.*ECONNREFUSED/);
    assert.equal(everythingIn(thrown).includes(ADMIN_SECRET), false);
  });
});

async function uploadPhotoOf(personId: string): Promise<void> {
  const path = `persons/${personId}`;

  await (onPhotoUploaded.run as (event: unknown) => unknown)({
    data: { id: `${storageBucket.value()}/${path}/1`, name: path, updated: "2026-12-24T10:00:00.000Z" },
  });
}

function restoreEnvironmentVariable(name: string, value: string | undefined): void {
  if (value === undefined) {
    delete process.env[name];
  } else {
    process.env[name] = value;
  }
}
