import { hasuraDataOrThrow } from "../../platform/hasura/hasura_data_or_throw";

export async function getUserName(uid: string): Promise<string | null> {
  const data = await hasuraDataOrThrow({
    query: `
      query getUserName($uid: uuid!) {
        authUsersDataByPk(uid: $uid) {
          name
        }
      }
    `,
    variables: { uid },
    operationName: "getUserName",
  });

  return data["authUsersDataByPk"]?.["name"] ?? null;
}
