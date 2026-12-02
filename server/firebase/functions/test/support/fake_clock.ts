import { KhenEtfiClock } from "../../src/khen_etfi/core/khen_etfi_call_pacer";

interface PendingSleep {
  wakeAt: number;
  wake: () => void;
}

export class FakeClock implements KhenEtfiClock {
  private time = 0;
  private pending: PendingSleep[] = [];

  now(): number {
    return this.time;
  }

  sleep(ms: number): Promise<void> {
    return new Promise((wake) => this.pending.push({ wakeAt: this.time + ms, wake }));
  }

  async untilSomeoneSleeps(): Promise<void> {
    while (this.pending.length === 0) {
      await new Promise((resolve) => setImmediate(resolve));
    }
  }

  async runUntilSettled<T>(work: Promise<T>): Promise<T> {
    let settled = false;
    const tracked = work.finally(() => {
      settled = true;
    });
    tracked.catch(() => undefined);

    while (!settled) {
      await new Promise((resolve) => setImmediate(resolve));
      this.wakeEarliestSleeper();
    }

    return tracked;
  }

  private wakeEarliestSleeper(): void {
    if (this.pending.length === 0) return;

    this.pending.sort((a, b) => a.wakeAt - b.wakeAt);
    const [earliest] = this.pending.splice(0, 1);
    this.time = Math.max(this.time, earliest.wakeAt);
    earliest.wake();
  }
}
