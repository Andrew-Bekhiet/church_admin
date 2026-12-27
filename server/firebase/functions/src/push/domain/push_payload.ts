export interface PushPayload {
  notification: { title: string; body: string };
  data: Record<string, string>;
  android?: { priority: "high"; notification: { tag: string } };
  apns?: { headers: { "apns-collapse-id": string } };
}
