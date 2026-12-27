import { createHmac } from "node:crypto";
import { isSameSecret } from "../../platform/pure/is_same_secret";

const TOLERATED_CLOCK_DIFFERENCE_SECONDS = 300;

export function isSignedByCoreWithinTolerance({
  rawBody,
  timestampHeader,
  signatureHeader,
  secret,
  nowSeconds,
}: {
  rawBody: Buffer | undefined;
  timestampHeader: string | undefined;
  signatureHeader: string | undefined;
  secret: string;
  nowSeconds: number;
}): boolean {
  const timestamp = Number(timestampHeader);
  const isTimestampWithinTolerance = rawBody !== undefined &&
    timestampHeader !== undefined &&
    timestampHeader.trim() !== "" &&
    Number.isFinite(timestamp) &&
    Math.abs(nowSeconds - timestamp) <= TOLERATED_CLOCK_DIFFERENCE_SECONDS;

  if (!isTimestampWithinTolerance) return false;

  const expectedSignature = "sha256=" +
    createHmac("sha256", secret)
      .update(`${timestampHeader}.`)
      .update(rawBody)
      .digest("hex");

  return isSameSecret(signatureHeader, expectedSignature);
}
