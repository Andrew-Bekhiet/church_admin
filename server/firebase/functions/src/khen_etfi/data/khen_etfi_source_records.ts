import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import { churchWideAssignmentsOf } from "../domain/khen_etfi_church_wide_assignment";
import { KhenEtfiCohortId } from "../domain/khen_etfi_membership";
import { KhenEtfiSacramentDate } from "../domain/khen_etfi_sacrament";
import { FIRST_CORE_STUDY_YEAR, LAST_CORE_STUDY_YEAR } from "../domain/khen_etfi_study_year";
import { HUMAN_USER_TYPE } from "../domain/khen_etfi_user";
import { APPROVED_PERMISSION } from "../domain/khen_etfi_user_source_rows";
import { loadLiveChurchWideCohorts, loadReadAllDataHolders } from "./load_khen_etfi_church_wide_grants";

const SACRAMENT_HISTORY_PAGE_SIZE = 5000;
const UUID_BEFORE_EVERY_OTHER = "00000000-0000-0000-0000-000000000000";

export const ASSIGNABLE_USER_FILTER = `
  userType: { _eq: $humanUserType }
  person: {}
  permissions: { permission: { _eq: $approved } }
`;

export const SENDABLE_SERVANT_ASSIGNMENT_FILTER = `
  user: { ${ASSIGNABLE_USER_FILTER} }
  _or: [
    { adminOnService: { _isNull: true }, adminOnGroup: { _isNull: false } }
    {
      adminOnService: { _isNull: false }
      _or: [
        { serviceStudyYear: { _isNull: true } }
        {
          serviceStudyYear: {
            _gte: ${FIRST_CORE_STUDY_YEAR}
            _lte: ${LAST_CORE_STUDY_YEAR}
          }
        }
      ]
    }
  ]
`;

export interface KhenEtfiMembershipSource {
  personId: string;
  cohort: KhenEtfiCohortId;
}

async function rowsOf<Row>({
  operationName,
  variableDeclarations = "",
  rootFieldWithArguments,
  selectedFields,
  variables = {},
}: {
  operationName: string;
  variableDeclarations?: string;
  rootFieldWithArguments: string;
  selectedFields: string;
  variables?: Record<string, unknown>;
}): Promise<Row[]> {
  const rootField = rootFieldWithArguments.split("(")[0];
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query ${operationName}${variableDeclarations && `(${variableDeclarations})`} {
          ${rootFieldWithArguments} {
            ${selectedFields}
          }
        }
      `,
      variables,
      operationName,
    }),
  );

  return data[rootField];
}

async function idsOf(operationName: string, rootField: string): Promise<string[]> {
  const rows = await rowsOf<{ id: string }>({
    operationName,
    rootFieldWithArguments: `${rootField}(orderBy: { id: ASC })`,
    selectedFields: "id",
  });

  return rows.map((row) => row.id);
}

export const everyPersonId = () => idsOf("khenEtfiEveryPersonId", "persons");

export const everyServiceId = () => idsOf("khenEtfiEveryServiceId", "services");

export const everyGroupId = () => idsOf("khenEtfiEveryGroupId", "groups");

export const everyClassId = () => idsOf("khenEtfiEveryClassId", "classes");

export async function authIdsOfEveryHumanUserWithAPerson(): Promise<string[]> {
  const rows = await rowsOf<{ authId: string }>({
    operationName: "khenEtfiAuthIdsOfHumanUsersWithAPerson",
    variableDeclarations: "$humanUserType: String!",
    rootFieldWithArguments: `authUsersData(
      where: { userType: { _eq: $humanUserType }, authId: { _isNull: false }, person: {} }
      orderBy: { authId: ASC }
    )`,
    selectedFields: "authId",
    variables: { humanUserType: HUMAN_USER_TYPE },
  });

  return rows.map((row) => row.authId);
}

export async function everyServiceMembership(): Promise<KhenEtfiMembershipSource[]> {
  const rows = await rowsOf<{ personId: string; serviceId: string }>({
    operationName: "khenEtfiEveryServiceMembership",
    rootFieldWithArguments: "personsServices(orderBy: [{ serviceId: ASC }, { personId: ASC }])",
    selectedFields: "personId serviceId",
  });

  return rows.map((row) => ({
    personId: row.personId,
    cohort: { kind: "service", id: row.serviceId },
  }));
}

export async function everyGroupMembership(): Promise<KhenEtfiMembershipSource[]> {
  const rows = await rowsOf<{ personId: string; groupId: string }>({
    operationName: "khenEtfiEveryGroupMembership",
    rootFieldWithArguments: "personsGroups(orderBy: [{ groupId: ASC }, { personId: ASC }])",
    selectedFields: "personId groupId",
  });

  return rows.map((row) => ({
    personId: row.personId,
    cohort: { kind: "group", id: row.groupId },
  }));
}

export async function everyLiveClassMembership(): Promise<KhenEtfiMembershipSource[]> {
  const rows = await rowsOf<{ personId: string; classId: string }>({
    operationName: "khenEtfiEveryLiveClassMembership",
    rootFieldWithArguments: `classesPersons(
      where: { person: { deletedAt: { _isNull: true } }, class: { deletedAt: { _isNull: true } } }
      orderBy: [{ classId: ASC }, { personId: ASC }]
    )`,
    selectedFields: "personId classId",
  });

  return rows.map((row) => ({
    personId: row.personId,
    cohort: { kind: "class", id: row.classId },
  }));
}

export async function everySendableServantAssignmentPermissionId(): Promise<string[]> {
  const rows = await rowsOf<{ permissionId: string }>({
    operationName: "khenEtfiEverySendableServantAssignmentPermissionId",
    variableDeclarations: "$humanUserType: String!, $approved: String!",
    rootFieldWithArguments: `authUsersAdminOn(
      where: { ${SENDABLE_SERVANT_ASSIGNMENT_FILTER} }
      orderBy: { permissionId: ASC }
    )`,
    selectedFields: "permissionId",
    variables: { humanUserType: HUMAN_USER_TYPE, approved: APPROVED_PERMISSION },
  });

  return rows.map((row) => row.permissionId);
}

export async function everyChurchWideAssignmentRef(): Promise<string[]> {
  const liveCohorts = await loadLiveChurchWideCohorts();

  return (await loadReadAllDataHolders())
    .flatMap((holder) => churchWideAssignmentsOf(holder, liveCohorts))
    .map((assignment) => assignment.ref);
}

const SACRAMENT_HISTORY_SOURCES = [
  { kind: "confession", rootField: "historyConfessionHistory" },
  { kind: "communion", rootField: "historyKodasHistory" },
] as const;

export async function sacramentDatesOfEveryPersonExceptRecordedBy(
  excludedRecorderUid: string,
  { onOrAfterDay }: { onOrAfterDay: string | null },
): Promise<Map<string, KhenEtfiSacramentDate[]>> {
  const datesByPerson = new Map<string, KhenEtfiSacramentDate[]>();

  for (const { kind, rootField } of SACRAMENT_HISTORY_SOURCES) {
    for await (const row of sacramentHistoryRows(rootField, excludedRecorderUid, onOrAfterDay)) {
      const dates = datesByPerson.get(row.personId) ?? [];

      dates.push({ kind, date: row.dayId });
      datesByPerson.set(row.personId, dates);
    }
  }

  datesByPerson.forEach((dates) => dates.sort(byKindInSourceOrderThenDate));

  return datesByPerson;
}

function byKindInSourceOrderThenDate(a: KhenEtfiSacramentDate, b: KhenEtfiSacramentDate): number {
  const kindOrder = (date: KhenEtfiSacramentDate) =>
    SACRAMENT_HISTORY_SOURCES.findIndex((source) => source.kind === date.kind);

  return kindOrder(a) - kindOrder(b) || a.date.localeCompare(b.date);
}

async function* sacramentHistoryRows(
  rootField: string,
  excludedRecorderUid: string,
  onOrAfterDay: string | null,
): AsyncGenerator<{ id: string; personId: string; dayId: string }> {
  const isFromADay = onOrAfterDay !== null;
  let afterId = UUID_BEFORE_EVERY_OTHER;

  for (;;) {
    const rows = await rowsOf<{ id: string; personId: string; dayId: string }>({
      operationName: "khenEtfiSacramentHistoryPage",
      variableDeclarations: `$afterId: uuid!, $excludedRecorderUid: uuid!${isFromADay ? ", $onOrAfterDay: date!" : ""}`,
      rootFieldWithArguments: `${rootField}(
        where: {
          id: { _gt: $afterId }
          recordedBy: { _neq: $excludedRecorderUid }
          ${isFromADay ? "dayId: { _gte: $onOrAfterDay }" : ""}
        }
        orderBy: { id: ASC }
        limit: ${SACRAMENT_HISTORY_PAGE_SIZE}
      )`,
      selectedFields: "id personId dayId",
      variables: { afterId, excludedRecorderUid, ...(isFromADay ? { onOrAfterDay } : {}) },
    });

    yield* rows;

    if (rows.length < SACRAMENT_HISTORY_PAGE_SIZE) return;

    afterId = rows[rows.length - 1].id;
  }
}
