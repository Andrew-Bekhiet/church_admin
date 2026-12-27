import { hasuraDataOrThrow } from "../../platform/hasura/hasura_data_or_throw";

export async function humanUserUidOfAuthId(authId: string): Promise<string | null> {
  const data = await hasuraDataOrThrow({
    query: `
      query khenEtfiHumanUserUid($authId: String!) {
        authUsersData(where: { authId: { _eq: $authId }, userType: { _eq: "human" } }) {
          uid
        }
      }
    `,
    variables: { authId },
    operationName: "khenEtfiHumanUserUid",
  });
  const [user]: { uid: string }[] = data["authUsersData"];

  return user?.uid ?? null;
}
