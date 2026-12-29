import { getRemoteConfig } from "firebase-admin/remote-config";

const ENABLE_ACCOUNT_CLAIMING_BY_EMAIL_KEY = "enableAccountClaimingByEmail";

export async function isAccountClaimingByEmailEnabled(): Promise<boolean> {
  if (process.env.FUNCTIONS_EMULATOR) return true;

  try {
    const template = await getRemoteConfig().getServerTemplate({
      defaultConfig: { [ENABLE_ACCOUNT_CLAIMING_BY_EMAIL_KEY]: true },
    });

    return template.evaluate().getBoolean(ENABLE_ACCOUNT_CLAIMING_BY_EMAIL_KEY);
  } catch (e) {
    console.error("Could not read account-claiming feature flag", e);

    return false;
  }
}
