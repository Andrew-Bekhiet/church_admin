import { cairoDayOf } from "../../platform/pure/cairo_time";
import { hasuraDataOrThrow } from "../../platform/hasura/hasura_data_or_throw";
import { ScreenCaptureAttemptRow, ScreenCaptureAttemptsSummary } from "../domain/screen_capture_attempt";

export async function summarizeScreenCaptureAttemptsOfSameUserKindAndCairoDay({
  uid,
  capture_kind,
  recorded_at,
}: ScreenCaptureAttemptRow): Promise<ScreenCaptureAttemptsSummary> {
  const { start, nextDayStart } = cairoDayOf(recorded_at);
  const data = await hasuraDataOrThrow({
    query: `
      query summarizeScreenCaptureAttemptsOfSameUserKindAndCairoDay(
        $uid: uuid!
        $captureKind: String!
        $dayStart: timestamptz!
        $nextDayStart: timestamptz!
      ) {
        operationsScreenCaptureAttemptsAggregate(
          where: {
            uid: { _eq: $uid }
            captureKind: { _eq: $captureKind }
            recordedAt: { _gte: $dayStart, _lt: $nextDayStart }
          }
        ) {
          aggregate {
            count
            max {
              recordedAt
            }
          }
        }
      }
    `,
    variables: {
      uid,
      captureKind: capture_kind,
      dayStart: start.toISO(),
      nextDayStart: nextDayStart.toISO(),
    },
    operationName: "summarizeScreenCaptureAttemptsOfSameUserKindAndCairoDay",
  });

  const { count, max } =
    data.operationsScreenCaptureAttemptsAggregate.aggregate;

  return { count, lastRecordedAt: max.recordedAt };
}
