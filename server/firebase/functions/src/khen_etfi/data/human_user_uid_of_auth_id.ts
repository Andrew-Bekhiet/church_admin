import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";

export async function humanUserUidOfAuthId(authId: string): Promise<string | null> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiHumanUserUid($authId: String!) {
          authUsersData(where: { authId: { _eq: $authId }, userType: { _eq: "human" } }) {
            uid
          }
        }
      `,
      variables: { authId },
      operationName: "khenEtfiHumanUserUid",
    }),
  );
  const [user]: { uid: string }[] = data["authUsersData"];

  return user?.uid ?? null;
}
