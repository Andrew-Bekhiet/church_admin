import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";

const KHEN_ETFI_ACCOUNT_USER_TYPE = "khen_etfi_bot";

export async function khenEtfiAccountUid(): Promise<string> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiAccountUid($userType: String!) {
          authUsersData(where: { userType: { _eq: $userType } }) {
            uid
          }
        }
      `,
      variables: { userType: KHEN_ETFI_ACCOUNT_USER_TYPE },
      operationName: "khenEtfiAccountUid",
    }),
  );
  const [account]: { uid: string }[] = data["authUsersData"];

  if (!account) throw new Error("The Khen Etfi account does not exist");

  return account.uid;
}
