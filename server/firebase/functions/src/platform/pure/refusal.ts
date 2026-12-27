export type RefusalCode =
  | "aborted"
  | "already-exists"
  | "failed-precondition"
  | "internal"
  | "invalid-argument"
  | "not-found"
  | "permission-denied";

/** A "no" the app reads. `answeringRefusals` answers it with the same code, message and details. */
export class Refusal extends Error {
  constructor(readonly code: RefusalCode, message: string, readonly details?: unknown) {
    super(message);
  }
}
