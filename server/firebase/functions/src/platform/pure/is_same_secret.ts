import { createHash, timingSafeEqual } from "node:crypto";

export function isSameSecret(received: string | undefined, configured: string) {
  return received !== undefined &&
    timingSafeEqual(
      fixedLengthDigestOf(received),
      fixedLengthDigestOf(configured),
    );
}

function fixedLengthDigestOf(secret: string): Buffer {
  return createHash("sha256").update(secret).digest();
}
