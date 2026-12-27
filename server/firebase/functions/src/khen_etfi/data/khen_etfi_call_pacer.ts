export interface KhenEtfiClock {
  now(): number;
  sleep(ms: number): Promise<void>;
}

const realClock: KhenEtfiClock = {
  now: () => Date.now(),
  sleep: (ms) => new Promise((resolve) => setTimeout(resolve, ms)),
};

const ONE_MINUTE_MS = 60_000;
const CALLS_PER_MINUTE_BELOW_CORE_LIMIT_OF_1200 = 1000;
const DEFAULT_MAX_ATTEMPTS = 6;
const FIRST_BACKOFF_MS = 1_000;
const LONGEST_BACKOFF_MS = 60_000;

export class KhenEtfiCallPacer {
  readonly maxAttempts: number;
  private readonly clock: KhenEtfiClock;
  private readonly msBetweenCalls: number;
  private nextCallAt = 0;

  constructor({
    clock = realClock,
    callsPerMinute = CALLS_PER_MINUTE_BELOW_CORE_LIMIT_OF_1200,
    maxAttempts = DEFAULT_MAX_ATTEMPTS,
  }: { clock?: KhenEtfiClock; callsPerMinute?: number; maxAttempts?: number } = {}) {
    this.clock = clock;
    this.msBetweenCalls = Math.ceil(ONE_MINUTE_MS / callsPerMinute);
    this.maxAttempts = maxAttempts;
  }

  async waitForTurn(): Promise<void> {
    const now = this.clock.now();
    const turnAt = Math.max(now, this.nextCallAt);

    this.nextCallAt = turnAt + this.msBetweenCalls;

    if (turnAt > now) await this.clock.sleep(turnAt - now);
  }

  async backOff(
    { attempt, retryAfterMs }: { attempt: number; retryAfterMs: number | null },
  ): Promise<void> {
    const waitMs = retryAfterMs ??
      Math.min(FIRST_BACKOFF_MS * 2 ** (attempt - 1), LONGEST_BACKOFF_MS);

    this.nextCallAt = Math.max(this.nextCallAt, this.clock.now() + waitMs);
    await this.clock.sleep(waitMs);
  }
}
