import assert from "node:assert/strict";
import { createHmac } from "node:crypto";
import { describe, it } from "node:test";
import { isSignedByCoreWithinTolerance } from "../../../src/khen_etfi/domain/core_event_signature";

const SECRET = "the-core-events-secret";
const NOW_SECONDS = 1796220000;
const RAW_BODY = Buffer.from('{"id":"evt_1","type":"ping","occurred_at":"2026-12-02T10:00:00.000Z","data":{}}');

function signatureOf(timestamp: string, rawBody: Buffer, secret = SECRET): string {
  return "sha256=" + createHmac("sha256", secret).update(`${timestamp}.`).update(rawBody).digest("hex");
}

function isSigned(overrides: {
  timestamp?: string | undefined;
  signature?: string | undefined;
  rawBody?: Buffer | undefined;
} = {}): boolean {
  const timestamp = "timestamp" in overrides ? overrides.timestamp : String(NOW_SECONDS);
  const rawBody = "rawBody" in overrides ? overrides.rawBody : RAW_BODY;

  return isSignedByCoreWithinTolerance({
    rawBody,
    timestampHeader: timestamp,
    signatureHeader: "signature" in overrides
      ? overrides.signature
      : signatureOf(timestamp ?? "", RAW_BODY),
    secret: SECRET,
    nowSeconds: NOW_SECONDS,
  });
}

describe("isSignedByCoreWithinTolerance", () => {
  it("accepts the HMAC of the timestamp and the raw body", () => {
    assert.equal(isSigned(), true);
  });

  it("refuses a body changed after signing", () => {
    assert.equal(isSigned({ rawBody: Buffer.from(RAW_BODY.toString().replace("ping", "push.send")) }), false);
  });

  it("refuses a signature made with another secret", () => {
    assert.equal(
      isSigned({ signature: signatureOf(String(NOW_SECONDS), RAW_BODY, "another-secret") }),
      false,
    );
  });

  it("refuses a missing signature or one without the sha256= prefix", () => {
    assert.equal(isSigned({ signature: undefined }), false);
    assert.equal(isSigned({ signature: signatureOf(String(NOW_SECONDS), RAW_BODY).slice("sha256=".length) }), false);
  });

  it("accepts a timestamp 300 seconds away and refuses one 301 seconds away, either way", () => {
    for (const offset of [-300, 300]) {
      const timestamp = String(NOW_SECONDS + offset);

      assert.equal(isSigned({ timestamp, signature: signatureOf(timestamp, RAW_BODY) }), true);
    }

    for (const offset of [-301, 301]) {
      const timestamp = String(NOW_SECONDS + offset);

      assert.equal(isSigned({ timestamp, signature: signatureOf(timestamp, RAW_BODY) }), false);
    }
  });

  it("refuses a missing or non-numeric timestamp", () => {
    assert.equal(isSigned({ timestamp: undefined }), false);
    assert.equal(isSigned({ timestamp: "soon", signature: signatureOf("soon", RAW_BODY) }), false);
  });

  it("refuses a request without a body", () => {
    assert.equal(isSigned({ rawBody: undefined }), false);
  });
});
