import assert from "node:assert/strict";
import { afterEach, describe, it, mock } from "node:test";
import { runKhenEtfiSyncCommand } from "../../src/khen_etfi/khen_etfi_sync_command";

const CORE_ENVIRONMENT_NAMES = ["KHEN_ETFI_CORE_URL", "KHEN_ETFI_INTEGRATION_KEY"] as const;

describe("runKhenEtfiSyncCommand", () => {
  const savedValues = CORE_ENVIRONMENT_NAMES.map((name) => process.env[name]);

  afterEach(() => {
    CORE_ENVIRONMENT_NAMES.forEach((name, index) => {
      const savedValue = savedValues[index];

      if (savedValue === undefined) {
        delete process.env[name];
      } else {
        process.env[name] = savedValue;
      }
    });
    mock.restoreAll();
  });

  it("refuses to start until every variable it needs is set, naming the unset ones", async () => {
    const errors = mock.method(console, "error", () => undefined);
    process.env.KHEN_ETFI_CORE_URL = "http://127.0.0.1:9";
    delete process.env.KHEN_ETFI_INTEGRATION_KEY;

    const exitCode = await runKhenEtfiSyncCommand(["first-sync"]);

    assert.equal(exitCode, 2);
    const errorText = JSON.stringify(errors.mock.calls.map((call) => call.arguments));
    assert.match(errorText, /KHEN_ETFI_INTEGRATION_KEY/);
    assert.doesNotMatch(errorText, /KHEN_ETFI_CORE_URL|127\.0\.0\.1/);
  });

  it("refuses a command it does not know", async () => {
    mock.method(console, "error", () => undefined);

    assert.equal(await runKhenEtfiSyncCommand(["sync-everything"]), 2);
  });
});
