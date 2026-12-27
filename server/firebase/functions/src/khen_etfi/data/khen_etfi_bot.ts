import { hasuraDataOrThrow } from "../../platform/hasura/hasura_data_or_throw";

const KHEN_ETFI_BOT_USER_TYPE = "khen_etfi_bot";

export async function khenEtfiBotUid(): Promise<string> {
  const data = await hasuraDataOrThrow({
    query: `
      query khenEtfiBotUid($userType: String!) {
        authUsersData(where: { userType: { _eq: $userType } }) {
          uid
        }
      }
    `,
    variables: { userType: KHEN_ETFI_BOT_USER_TYPE },
    operationName: "khenEtfiBotUid",
  });
  const [bot]: { uid: string }[] = data["authUsersData"];

  if (!bot) throw new Error("The Khen Etfi bot does not exist");

  return bot.uid;
}
