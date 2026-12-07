import { BatchResponse, FirebaseMessagingError, Message } from "firebase-admin/messaging";

export function fakeSend(errorCodeByTarget: Record<string, string> = {}) {
  const sent: Message[] = [];

  async function send(messages: Message[]): Promise<BatchResponse> {
    sent.push(...messages);

    const responses = messages.map((message) => {
      const target = "fid" in message ? message.fid : (message as { token: string }).token;
      const code = errorCodeByTarget[target];

      return code === undefined
        ? { success: true, messageId: "message-id" }
        : {
          success: false,
          error: { code } as FirebaseMessagingError,
        };
    });
    const failureCount = responses.filter((response) => !response.success).length;

    return {
      responses,
      failureCount,
      successCount: responses.length - failureCount,
    };
  }

  return { send, sent };
}

export function sortedByTarget(messages: Message[]): Message[] {
  const targetOf = (message: Message) =>
    "fid" in message ? message.fid : (message as { token: string }).token;

  return [...messages].sort((a, b) => targetOf(a).localeCompare(targetOf(b)));
}
