import type { CallableRequest } from "firebase-functions/v2/https";
import { HttpsError } from "firebase-functions/v2/https";

export interface Caller {
  authId: string;
  uid?: string;
  signedInAt?: Date;
}

export type AnswerToApp =
  | { result: unknown }
  | { error: { status: string; message: string; details?: unknown } };

/** What the app receives, worked out the way `onCall` answers a request. */
export async function answerToApp(
  callable: { run(request: CallableRequest<unknown>): unknown },
  data: unknown,
  caller?: Caller,
): Promise<AnswerToApp> {
  try {
    return { result: await callable.run(callableRequestOf(data, caller)) };
  } catch (e) {
    const answered = e instanceof HttpsError ? e : new HttpsError("internal", "INTERNAL");

    return { error: JSON.parse(JSON.stringify(answered)) };
  }
}

export function errorAnswer(status: string, message: string): AnswerToApp {
  return { error: { status, message } };
}

function callableRequestOf(data: unknown, caller?: Caller): CallableRequest<unknown> {
  return {
    data,
    acceptsStreaming: false,
    rawRequest: {},
    auth: caller && {
      uid: caller.authId,
      token: {
        uid: caller.authId,
        auth_time: (caller.signedInAt ?? new Date("2026-12-24T10:00:00Z")).getTime() / 1000,
        ...(caller.uid ? { "x-hasura-user-id": caller.uid } : {}),
      },
    },
  } as unknown as CallableRequest<unknown>;
}
