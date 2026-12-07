import { KhenEtfiSyncKind } from "../domain/khen_etfi_record";
import { assertValidKhenEtfiRef } from "../domain/khen_etfi_ref";
import { KhenEtfiSacramentDate } from "../domain/khen_etfi_sacrament";
import { khenEtfiCoreUrl, khenEtfiIntegrationKey } from "../../secrets";

const DEFAULT_TIMEOUT_MS = 10_000;
const TOO_MANY_REQUESTS = 429;
const FIRST_SERVER_ERROR = 500;

export type KhenEtfiCoreCollection =
  | "people"
  | "cohorts"
  | "users"
  | "assignments";

export const KHEN_ETFI_CORE_COLLECTION_OF_KIND: Record<KhenEtfiSyncKind, KhenEtfiCoreCollection> = {
  person: "people",
  cohort: "cohorts",
  user: "users",
  assignment: "assignments",
};

export interface KhenEtfiCoreConfig {
  baseUrl: string;
  integrationKey: string;
  timeoutMs?: number;
}

export class KhenEtfiCoreClient {
  constructor(private readonly config: KhenEtfiCoreConfig) {}

  static fromSecrets(): KhenEtfiCoreClient {
    return new KhenEtfiCoreClient({
      baseUrl: khenEtfiCoreUrl.value(),
      integrationKey: khenEtfiIntegrationKey.value(),
    });
  }

  async putRecord(
    collection: KhenEtfiCoreCollection,
    ref: string,
    record: object,
  ): Promise<void> {
    await this.put(`${collection}/${assertValidKhenEtfiRef(ref)}`, {
      collection,
      ref,
    }, record);
  }

  async putSacraments(
    personRef: string,
    sacraments: KhenEtfiSacramentDate[],
  ): Promise<void> {
    await this.put(`people/${assertValidKhenEtfiRef(personRef)}/sacraments`, {
      collection: "people/sacraments",
      ref: personRef,
    }, { sacraments });
  }

  private async put(
    integrationPath: string,
    target: { collection: string; ref: string },
    body: object,
  ): Promise<void> {
    const { collection, ref } = target;
    const url = `${this.config.baseUrl.replace(/\/+$/, "")}` +
      `/v1/integration/${integrationPath}`;
    let response: Response;

    try {
      response = await fetch(url, {
        method: "PUT",
        headers: {
          "X-Integration-Key": this.config.integrationKey,
          "Content-Type": "application/json",
        },
        body: JSON.stringify(body),
        signal: AbortSignal.timeout(this.config.timeoutMs ?? DEFAULT_TIMEOUT_MS),
      });
    } catch (e) {
      throw new Error(
        `The Khen Etfi Core did not answer PUT ${collection} ${ref}: ${String(e)}`,
      );
    }

    if (response.ok) return;

    const answer = await response.json().catch(() => null);

    if (
      response.status === TOO_MANY_REQUESTS ||
      response.status >= FIRST_SERVER_ERROR
    ) {
      throw new Error(
        `The Khen Etfi Core answered ${response.status} to PUT ${collection} ${ref}`,
      );
    }

    console.error("The Khen Etfi Core refused a record, not retrying", {
      status: response.status,
      collection,
      ref,
      details: answer?.error?.details ?? null,
    });
  }
}
