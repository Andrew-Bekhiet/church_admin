import * as fs from "node:fs/promises";
import * as path from "node:path";
import { hasuraDataOrThrow } from "../../platform/hasura/hasura_data_or_throw";
import { ExportPermission } from "../domain/export_permission";
import { ExportSelection } from "../domain/export_selection";
import { ExportPayload } from "../domain/to_excel";
import { buildExportVariables } from "./build_export_variables";

export async function getExportPermissions(
  uid: string,
  { areasIds, servicesIds, classesIds, groupsIds }: ExportSelection,
): Promise<ExportPermission[]> {
  const data = await hasuraDataOrThrow({
    query: await readQuery("authorize_export_request"),
    variables: { uid, areasIds, servicesIds, classesIds, groupsIds },
    operationName: "authorizeExportRequest",
  });

  return data["authUsersPermissionsByEntityId"];
}

export async function getExportPayloadAsUser(
  uid: string,
  selection: ExportSelection,
): Promise<ExportPayload> {
  return hasuraDataOrThrow({
    query: await readQuery("export_data"),
    variables: buildExportVariables(selection),
    operationName: "exportData",
    asUser: uid,
    asRole: "user",
  });
}

function readQuery(name: string): Promise<string> {
  return fs.readFile(path.join(__dirname, "..", `${name}.graphql`), "utf8");
}
