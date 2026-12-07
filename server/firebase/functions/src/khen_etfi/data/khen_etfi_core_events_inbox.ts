import { DateTime } from "luxon";
import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import { CoreEvent } from "../domain/core_event";

const INBOX_PRIMARY_KEY_CONSTRAINT = "khen_etfi_core_events_pkey";

interface HasuraError {
  message?: string;
  extensions?: { code?: string };
}

export async function isCoreEventRecorded(id: string): Promise<boolean> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiCoreEventRecorded($id: String!) {
          integrationKhenEtfiCoreEventsByPk(id: $id) {
            id
          }
        }
      `,
      variables: { id },
      operationName: "khenEtfiCoreEventRecorded",
    }),
  );

  return data["integrationKhenEtfiCoreEventsByPk"] != null;
}

export async function fieldsChangedByPersonEventsOccurredAfter({
  type,
  personRef,
  occurredAt,
}: {
  type: string;
  personRef: string;
  occurredAt: string;
}): Promise<Set<string>> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiEventsOfPersonOccurredAfter(
          $type: String!
          $personRef: jsonb!
          $occurredAt: timestamptz!
        ) {
          integrationKhenEtfiCoreEvents(
            where: {
              type: { _eq: $type }
              occurredAt: { _gt: $occurredAt }
              data: { _contains: $personRef }
            }
          ) {
            data
          }
        }
      `,
      variables: { type, personRef: { person_ref: personRef }, occurredAt },
      operationName: "khenEtfiEventsOfPersonOccurredAfter",
    }),
  );
  const laterEvents: { data: { changes?: Record<string, unknown> } }[] =
    data["integrationKhenEtfiCoreEvents"];

  return new Set(laterEvents.flatMap((event) => Object.keys(event.data.changes ?? {})));
}

export interface ChangesRecordedWithTheEvent {
  operationName: string;
  variableDefinitions?: string;
  fields?: string;
  variables?: Record<string, unknown>;
  asUser?: string;
}

export async function recordCoreEventWithChangesUnlessRecorded(
  event: CoreEvent,
  appliedAt: DateTime | null,
  {
    operationName,
    variableDefinitions = "",
    fields = "",
    variables = {},
    asUser,
  }: ChangesRecordedWithTheEvent,
): Promise<"recorded" | "already_recorded"> {
  const response = await makeGraphqlRequest({
    query: `
      mutation ${operationName}(
        $coreEvent: IntegrationKhenEtfiCoreEventsInsertInput!
        ${variableDefinitions}
      ) {
        recordedCoreEvent: insertIntegrationKhenEtfiCoreEventsOne(object: $coreEvent) {
          id
        }
        ${fields}
      }
    `,
    variables: {
      ...variables,
      coreEvent: {
        id: event.id,
        type: event.type,
        occurredAt: event.occurred_at,
        data: event.data,
        appliedAt: appliedAt?.toUTC().toISO() ?? null,
      },
    },
    operationName,
    asUser,
  });
  const errors: HasuraError[] | undefined = response.data?.["errors"];

  if (errors?.some(isInboxPrimaryKeyViolation)) return "already_recorded";

  dataOrThrow(response);

  return "recorded";
}

export async function deleteCoreEventsReceivedBefore(receivedBefore: DateTime): Promise<number> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        mutation deleteKhenEtfiCoreEventsReceivedBefore($receivedBefore: timestamptz!) {
          deleteIntegrationKhenEtfiCoreEvents(where: { receivedAt: { _lt: $receivedBefore } }) {
            affectedRows
          }
        }
      `,
      variables: { receivedBefore: receivedBefore.toUTC().toISO() },
      operationName: "deleteKhenEtfiCoreEventsReceivedBefore",
    }),
  );

  return data["deleteIntegrationKhenEtfiCoreEvents"].affectedRows;
}

function isInboxPrimaryKeyViolation(error: HasuraError): boolean {
  return error.extensions?.code === "constraint-violation" &&
    (error.message ?? "").includes(`"${INBOX_PRIMARY_KEY_CONSTRAINT}"`);
}
