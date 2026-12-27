import { hasuraDataOrThrow } from "../hasura/hasura_data_or_throw";

export interface CallerApproval {
  isApproved: boolean;
  uidLinkedToAuthId: string | null;
}

interface PermissionRow {
  permission: string;
}

export async function getCallerApproval(
  { claimedUid, authId }: { claimedUid: string; authId: string },
): Promise<CallerApproval> {
  const data = await hasuraDataOrThrow({
    query: `
      query getCallerApproval($claimedUid: uuid!, $authId: String!) {
        userOfClaimedUid: authUsersData(where: { uid: { _eq: $claimedUid } }, limit: 1) {
          permissions {
            permission
          }
        }
        userOfAuthId: authUsersData(where: { authId: { _eq: $authId } }, limit: 1) {
          uid
        }
      }
    `,
    variables: { claimedUid, authId },
    operationName: "getCallerApproval",
  });
  const permissions: PermissionRow[] = data["userOfClaimedUid"][0]?.["permissions"] ?? [];

  return {
    isApproved: permissions.some(({ permission }) => permission === "approved"),
    uidLinkedToAuthId: data["userOfAuthId"][0]?.["uid"] ?? null,
  };
}
