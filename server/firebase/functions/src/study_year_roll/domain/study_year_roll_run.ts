export interface StudyYearRollRunRow {
  id: number;
  season_year: number;
  status: "succeeded" | "failed" | "missed";
  recorded_at: string;
  error: string | null;
  step_counts: Record<string, unknown> | null;
}

export type UnsuccessfulStudyYearRollRunRow = StudyYearRollRunRow & { status: "failed" | "missed" };

export function isUnsuccessful(run: StudyYearRollRunRow): run is UnsuccessfulStudyYearRollRunRow {
  return run.status === "failed" || run.status === "missed";
}
