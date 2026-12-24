export type ScreenCaptureKind = "screenshot" | "screen_recording";

export interface ScreenCaptureAttemptRow {
  id: number;
  uid: string;
  capture_kind: ScreenCaptureKind;
  recorded_at: string;
}

export interface ScreenCaptureAttemptsSummary {
  count: number;
  lastRecordedAt: string;
}
