import { storageBucket } from "firebase-functions/params";
import assert from "node:assert/strict";
import { createServer, Server } from "node:http";
import { AddressInfo } from "node:net";
import { afterEach, beforeEach, describe, it, vi } from "vitest";
import { inspect } from "node:util";
import { getUidOfAuthId } from "../../src/auth/data/accounts";
import { nullIfHasuraFails } from "../../src/hasura/null_if_hasura_fails";
import { onPhotoUploaded } from "../../src/storage_triggers";
import { closedLocalhostUrl } from "../support/fake_khen_etfi_core";

const ADMIN_SECRET = "admin-secret-of-the-failed-requests-test";
const PHOTO_OWNER_ID = "00000000-0000-4000-8000-000000000001";

async function startServerAnswering(status: number): Promise<Server> {
  const server = createServer((_, response) => {
    response.writeHead(status).end();
  });
  await new Promise<void>((resolve) => server.listen(0, "127.0.0.1", resolve));

  return server;
}

function everythingIn(value: unknown): string {
  return inspect(value, { depth: Infinity, showHidden: true, maxStringLength: Infinity });
}

describe("a failed Hasura request", () => {
  const originalServer = process.env.HASURA_SERVER;
  const originalSecret = process.env.HASURA_ADMIN_SECRET;
  let failingServer: Server;
  let logged: unknown[][];

  beforeEach(async () => {
    failingServer = await startServerAnswering(500);
    const { port } = failingServer.address() as AddressInfo;
    process.env.HASURA_SERVER = `http://127.0.0.1:${port}/v1/graphql`;
    process.env.HASURA_ADMIN_SECRET = ADMIN_SECRET;
    logged = [];
    vi.spyOn(console, "error").mockImplementation((...values: unknown[]) => logged.push(values));
  });

  afterEach(async () => {
    vi.restoreAllMocks();
    restoreEnvironmentVariable("HASURA_SERVER", originalServer);
    restoreEnvironmentVariable("HASURA_ADMIN_SECRET", originalSecret);
    await new Promise((resolve) => failingServer.close(resolve));
  });

  it("logs the operation and the status without the admin secret when it falls back", async () => {
    assert.equal(await nullIfHasuraFails(getUidOfAuthId("some-auth-id")), null);

    const log = everythingIn(logged);
    assert.match(log, /getUidOfAuthId.*500/);
    assert.equal(log.includes(ADMIN_SECRET), false);
  });

  it("logs and throws without the admin secret when it rethrows", async () => {
    const thrown = await uploadPhotoOf(PHOTO_OWNER_ID)
      .then(() => assert.fail("expected a failure"), (e: unknown) => e);

    assert.match(everythingIn(logged), /updatePhotoTime.*500/);
    assert.equal(everythingIn([logged, thrown]).includes(ADMIN_SECRET), false);
  });

  it("throws the connection failure without the admin secret when Hasura cannot be reached", async () => {
    process.env.HASURA_SERVER = `${await closedLocalhostUrl()}/v1/graphql`;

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
