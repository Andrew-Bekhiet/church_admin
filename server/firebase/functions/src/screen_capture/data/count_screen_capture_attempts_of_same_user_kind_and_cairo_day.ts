import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import { cairoDayOf } from "../domain/cairo_day";
import { ScreenCaptureAttemptRow } from "../domain/screen_capture_attempt";

export async function countScreenCaptureAttemptsOfSameUserKindAndCairoDay({
  uid,
  capture_kind,
  recorded_at,
}: ScreenCaptureAttemptRow): Promise<number> {
  const { start, nextDayStart } = cairoDayOf(recorded_at);
  const response = await makeGraphqlRequest({
    query: `
      query countScreenCaptureAttemptsOfSameUserKindAndCairoDay(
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
    operationName: "countScreenCaptureAttemptsOfSameUserKindAndCairoDay",
  });

  return dataOrThrow(response).operationsScreenCaptureAttemptsAggregate.aggregate.count;
}
