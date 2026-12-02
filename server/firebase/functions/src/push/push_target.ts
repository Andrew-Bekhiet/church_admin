export type PushTargetKind = "registration_token" | "installation_id";

export interface PushTarget {
  kind: PushTargetKind;
  token: string;
}

export function distinctPushTargetsOf(targets: PushTarget[]): PushTarget[] {
  const targetsByKindAndToken = new Map<string, PushTarget>();

  for (const { kind, token } of targets) {
    targetsByKindAndToken.set(`${kind}:${token}`, { kind, token });
  }

  return [...targetsByKindAndToken.values()];
}
