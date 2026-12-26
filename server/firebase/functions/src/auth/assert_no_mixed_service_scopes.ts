import { https } from "firebase-functions/v2";
import { AdminOnEntry } from "./caller_manages_scopes";

export function assertNoMixedServiceScopes(scopes: AdminOnEntry[]): void {
  const servicesCoveredAsAWhole = new Set(
    scopes
      .filter((scope) => scope.serviceStudyYear == null)
      .map((scope) => scope.adminOnService),
  );
  const hasMixedService = scopes.some((scope) =>
    scope.adminOnService != null && scope.serviceStudyYear != null &&
    servicesCoveredAsAWhole.has(scope.adminOnService)
  );

  if (!hasMixedService) return;

  throw new https.HttpsError(
    "failed-precondition",
    "user/mixed-service-scopes",
  );
}
