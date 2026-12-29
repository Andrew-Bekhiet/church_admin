import { getStorage } from "firebase-admin/storage";
import { storageBucket } from "firebase-functions/params";
import { https } from "firebase-functions/v2";
import * as fs from "fs";
import * as path from "path";
import * as z from "zod";
import { assertUserAuthenticatedAndApproved } from "../platform/callables/assert_caller";
import { HasuraRefusal, hasuraDataOrThrow } from "../platform/hasura/hasura_data_or_throw";
import { buildExportVariables } from "./data/build_export_variables";
import { buildWorkbookBuffer, type ExportPayload } from "./domain/to_excel";

const EXPORT_DOWNLOAD_URL_EXPIRY_MS = 1000 * 60 * 10; // 10 minutes

const ExportDataRequestData = z
  .object({
    areasIds: z.array(z.uuid()).default([]),
    servicesIds: z.array(z.uuid()).default([]),
    classesIds: z.array(z.uuid()).default([]),
    groupsIds: z.array(z.uuid()).default([]),
  })
  .refine(
    (data) =>
      (data.areasIds?.length ?? 0) +
          (data.servicesIds?.length ?? 0) +
          (data.classesIds?.length ?? 0) +
          (data.groupsIds?.length ?? 0) >
        0,
    {
      message:
        "At least one of areasIds, servicesIds, classesIds, groupsIds must be provided",
    },
  );

export const exportData = https.onCall({ memory: "512MiB" }, exportDataHandler);
export async function exportDataHandler(
  data: https.CallableRequest<z.infer<typeof ExportDataRequestData>>,
) {
  await assertUserAuthenticatedAndApproved(data.auth);

  const hasuraUID = data.auth?.token["x-hasura-user-id"];
  if (!hasuraUID) {
    throw new https.HttpsError("unauthenticated", "unauthenticated");
  }

  const requestData = ExportDataRequestData.safeParse(data.data);
  if (!requestData.success) {
    throw new https.HttpsError(
      "invalid-argument",
      "Invalid request data",
      requestData.error.issues,
    );
  }

  const {
    canExportAllAreas,
    canExportAllServices,
    canExportAllClasses,
    canExportAllGroups,
  } = await authenticateExportRequest({
    hasuraUID,
    exportDataRequest: requestData.data,
  });
  const canExportAll = canExportAllAreas &&
    canExportAllServices &&
    canExportAllClasses &&
    canExportAllGroups;

  if (!canExportAll) {
    console.error("User does not have permission to export requested data", {
      canExportAllAreas,
      canExportAllServices,
      canExportAllClasses,
      canExportAllGroups,
    });

    throw new https.HttpsError(
      "permission-denied",
      "User does not have permission to export requested data",
    );
  }

  const exportId = new Date().toISOString();

  const { areasIds, servicesIds, classesIds, groupsIds } = requestData.data;

  const payload = await fetchExportData({
    hasuraUID,
    areasIds,
    servicesIds,
    classesIds,
    groupsIds,
  });
  const workbookDataBuffer = buildWorkbookBuffer(payload);

  const file = getStorage()
    .bucket(storageBucket.value())
    .file(`exports/${hasuraUID}/${exportId}.xlsx`);
  await file.save(workbookDataBuffer, {
    metadata: {
      contentType:
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
    },
  });

  const [downloadUrl] = await file.getSignedUrl({
    version: "v4",
    action: "read",
    expires: Date.now() + EXPORT_DOWNLOAD_URL_EXPIRY_MS,
  });

  return { downloadUrl };
}

async function authenticateExportRequest({
  hasuraUID,
  exportDataRequest,
}: {
  hasuraUID: string;
  exportDataRequest: z.infer<typeof ExportDataRequestData>;
}): Promise<{
  canExportAllAreas: boolean;
  canExportAllServices: boolean;
  canExportAllClasses: boolean;
  canExportAllGroups: boolean;
}> {
  const permissions = await fetchExportPermissionsOrNoneWhenRefused({
    hasuraUID,
    exportDataRequest,
  });

  type EntityType = "any" | "area" | "service" | "class" | "group";

  const entitiesIdsByType: Record<EntityType, Set<string | null>> = permissions.reduce(
    (
      acc: Record<EntityType, Set<string | null>>,
      p: PermissionRecordResponse,
    ) => {
      const entityType = p.entityType as EntityType;
      acc[entityType] ??= new Set<string | null>();
      acc[entityType].add(p.entityId);

      return acc;
    },
    {} as Record<EntityType, Set<string | null>>,
  );

  if (entitiesIdsByType["any"] && entitiesIdsByType["any"].size > 0) {
    return {
      canExportAllAreas: true,
      canExportAllServices: true,
      canExportAllClasses: true,
      canExportAllGroups: true,
    };
  }

  const { areasIds, servicesIds, classesIds, groupsIds } = exportDataRequest;

  const canExportAllAreas = areasIds.every((id) =>
    entitiesIdsByType["area"]?.has(id)
  );
  const canExportAllServices = servicesIds.every((id) =>
    entitiesIdsByType["service"]?.has(id)
  );
  const canExportAllClasses = classesIds.every((id) =>
    entitiesIdsByType["class"]?.has(id)
  );
  const canExportAllGroups = groupsIds.every((id) =>
    entitiesIdsByType["group"]?.has(id)
  );

  return {
    canExportAllAreas,
    canExportAllServices,
    canExportAllClasses,
    canExportAllGroups,
  };
}

interface PermissionRecordResponse {
  allowExport: boolean;
  entityId: string | null;
  entityType: string;
}

async function fetchExportPermissionsOrNoneWhenRefused({
  hasuraUID,
  exportDataRequest,
}: {
  hasuraUID: string;
  exportDataRequest: z.infer<typeof ExportDataRequestData>;
}): Promise<PermissionRecordResponse[]> {
  try {
    const data = await hasuraDataOrThrow({
      query: await getAuthorizeExportRequestGQLQuery(),
      variables: {
        uid: hasuraUID,
        areasIds: exportDataRequest.areasIds,
        servicesIds: exportDataRequest.servicesIds,
        classesIds: exportDataRequest.classesIds,
        groupsIds: exportDataRequest.groupsIds,
      },
      operationName: "authorizeExportRequest",
    });

    return data["authUsersPermissionsByEntityId"];
  } catch (e) {
    if (!(e instanceof HasuraRefusal)) throw e;

    console.error("Failed to authorize the export", e);

    return [];
  }
}

async function fetchExportData({
  hasuraUID,
  areasIds,
  servicesIds,
  classesIds,
  groupsIds,
}: {
  hasuraUID: string;
  areasIds: string[];
  servicesIds: string[];
  classesIds: string[];
  groupsIds: string[];
}): Promise<ExportPayload> {
  const exportDataGQLQuery = await getExportDataGQLQuery();
  const variables = buildExportVariables({
    areasIds,
    servicesIds,
    classesIds,
    groupsIds,
  });

  try {
    return await hasuraDataOrThrow({
      query: exportDataGQLQuery,
      variables,
      operationName: "exportData",
      asUser: hasuraUID,
      asRole: "user",
    });
  } catch (e) {
    if (!(e instanceof HasuraRefusal)) throw e;

    console.error("Failed to fetch export data", e);

    throw new https.HttpsError("internal", "Failed to fetch export data");
  }
}

async function getAuthorizeExportRequestGQLQuery() {
  return await fs.promises.readFile(
    path.join(__dirname, "authorize_export_request.graphql"),
    "utf8",
  );
}

async function getExportDataGQLQuery() {
  return await fs.promises.readFile(
    path.join(__dirname, "export_data.graphql"),
    "utf8",
  );
}
