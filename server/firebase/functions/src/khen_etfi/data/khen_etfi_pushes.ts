import { DateTime } from "luxon";
import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import { KhenEtfiPush, pushRequested } from "../domain/khen_etfi_push";
import { ChangesRecordedWithTheEvent } from "./khen_etfi_core_events_inbox";

export function pushRecordedWithTheEvent(
  eventId: string,
  { recipients, title, body, code, params = {} }: KhenEtfiPush,
): ChangesRecordedWithTheEvent {
  return {
    operationName: "recordKhenEtfiPush",
    variableDefinitions: "$push: IntegrationKhenEtfiPushesInsertInput!",
    fields: `
      recordedPush: insertIntegrationKhenEtfiPushesOne(object: $push) {
        id
      }
    `,
    variables: { push: { id: eventId, recipients, title, body, code, params } },
  };
}

export async function unsentKhenEtfiPushOf(id: string): Promise<KhenEtfiPush | null> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query unsentKhenEtfiPush($id: String!) {
          integrationKhenEtfiPushes(where: { id: { _eq: $id }, sentAt: { _isNull: true } }) {
            recipients
            title
            body
            code
            params
          }
        }
      `,
      variables: { id },
      operationName: "unsentKhenEtfiPush",
    }),
  );
  const [unsent] = data["integrationKhenEtfiPushes"];

  return unsent === undefined ? null : pushRequested.parse(unsent);
}

export async function claimKhenEtfiPushUnlessSent(
  id: string,
  sentAt: DateTime,
): Promise<boolean> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        mutation claimKhenEtfiPush($id: String!, $sentAt: timestamptz!) {
          updateIntegrationKhenEtfiPushes(
            where: { id: { _eq: $id }, sentAt: { _isNull: true } }
            _set: { sentAt: $sentAt }
          ) {
            affectedRows
          }
        }
      `,
      variables: { id, sentAt: sentAt.toUTC().toISO() },
      operationName: "claimKhenEtfiPush",
    }),
  );

  return data["updateIntegrationKhenEtfiPushes"].affectedRows > 0;
}

export async function releaseKhenEtfiPushClaim(id: string): Promise<void> {
  dataOrThrow(
    await makeGraphqlRequest({
      query: `
        mutation releaseKhenEtfiPushClaim($id: String!) {
          updateIntegrationKhenEtfiPushes(
            where: { id: { _eq: $id } }
            _set: { sentAt: null }
          ) {
            affectedRows
          }
        }
      `,
      variables: { id },
      operationName: "releaseKhenEtfiPushClaim",
    }),
  );
}
