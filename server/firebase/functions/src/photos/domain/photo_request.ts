import { Refusal } from "../../platform/pure/refusal";
import { PhotoTable, photoTables } from "./photo_table";

export type PhotoAction = "read" | "write" | "delete";

export interface PhotoRequest {
  action: PhotoAction;
  table: PhotoTable;
  id: string;
  contentType?: string;
}

export function photoRequestOrRefusal(
  action: PhotoAction,
  { table, id, contentType }: Record<string, unknown>,
): PhotoRequest {
  if (table == null || id == null) throw invalid("'table' and 'id' parameters must be supplied");
  if (typeof table !== "string") throw invalid("'table' must be string");
  if (typeof id !== "string") throw invalid("'id' must be string");

  if (action !== "delete" && contentType != null && typeof contentType !== "string") {
    throw invalid("'contentType' must be string");
  }

  if (!isPhotoTable(table)) throw invalid("'table' must be one of " + JSON.stringify(photoTables));

  return { action, table, id, contentType: contentType as string | undefined };
}

function isPhotoTable(table: string): table is PhotoTable {
  return photoTables.some((photoTable) => photoTable === table);
}

function invalid(message: string): Refusal {
  return new Refusal("invalid-argument", message);
}
